//! Taking structures of 2, 3 or 4 fields apart into one vector per field, and back, with shuffles that x86 does in one
//! instruction. All in 128 bits: a 256-bit vector does the same thing in both of its halves.
use crate::cost::Cost;

/// Lanes of `a` then `b`, `u32::MAX` for any. Inputs come first in the numbering, then the results of the steps.
#[derive(Clone, Debug, PartialEq)]
pub struct Step {
    pub a: usize,
    pub b: usize,
    pub mask: Vec<u32>,
}

#[derive(Clone, Debug, Default)]
pub struct Mesh {
    pub steps: Vec<Step>,
    /// Which value is each output; `usize::MAX` when not wanted.
    pub out: Vec<usize>,
}

const ANY: u32 = u32::MAX;

struct Maker {
    inputs: usize,
    n: u32,
    steps: Vec<Step>,
}

impl Maker {
    fn add(&mut self, a: usize, b: usize, mask: Vec<u32>) -> usize {
        // Nothing moves: no step.
        if mask.iter().enumerate().all(|(i, &m)| m == ANY || m == i as u32) {
            return a;
        }
        let s = Step { a, b, mask };
        if let Some(i) = self.steps.iter().position(|x| *x == s) {
            return self.inputs + i;
        }
        self.steps.push(s);
        self.inputs + self.steps.len() - 1
    }
    /// A vector of lanes (value, lane), from any number of values as long as each lane keeps its place, from two otherwise.
    fn pick(&mut self, from: &[(usize, u32)]) -> Option<usize> {
        let mut values: Vec<usize> = from.iter().map(|f| f.0).collect();
        values.sort_unstable();
        values.dedup();
        if values.len() <= 2 {
            let (a, b) = (values[0], *values.last().unwrap());
            let mask = from.iter().map(|&(v, l)| if v == a { l } else { self.n + l }).collect();
            return Some(self.add(a, b, mask));
        }
        // Lanes of different vectors that never sit at the same place: blend them all, then put them in order.
        let mut at = vec![None; self.n as usize];
        for &(v, l) in from {
            if at[l as usize].replace(v).is_some() {
                return None;
            }
        }
        let mut acc = values[0];
        for (i, &v) in values.iter().enumerate().skip(1) {
            let mask = (0..self.n)
                .map(|l| match at[l as usize] {
                    Some(x) if x == v => self.n + l,
                    Some(x) if values[..i].contains(&x) => l,
                    _ => ANY,
                })
                .collect();
            acc = self.add(acc, v, mask);
        }
        Some(self.add(acc, acc, from.iter().map(|f| f.1).collect()))
    }
}

/// From `k` consecutive vectors of `n` lanes, the fields that are wanted.
pub fn split(k: usize, n: u32, want: &[bool]) -> Mesh {
    let mut m = Maker { inputs: k, n, steps: Vec::new() };
    let mut out = vec![usize::MAX; k];
    let place = |f: usize, i: u32| {
        let e = f as u32 + k as u32 * i;
        ((e / n) as usize, e % n)
    };
    let chunk = n / k as u32;
    if k.is_power_of_two() && chunk >= 1 && k as u32 * chunk == n && !(k == 2 && chunk == 1) {
        // Fields together inside each vector, then a transposition of these pieces.
        let rows: Vec<usize> = (0..k)
            .map(|r| {
                let mask = (0..n).map(|l| (l / chunk) + (l % chunk) * k as u32).collect();
                if chunk == 1 { r } else { m.add(r, r, mask) }
            })
            .collect();
        // Pieces `f` of rows (0, 1) then (2, 3).
        let unpack = |m: &mut Maker, a: usize, b: usize, unit: u32, high: bool| {
            // Pairs of units, one of each, from the low or high half.
            let half = if high { n / 2 } else { 0 };
            let mask = (0..n)
                .map(|l| {
                    let (u, i) = (l / unit, l % unit);
                    half + (u / 2) * unit + i + if u % 2 == 1 { n } else { 0 }
                })
                .collect();
            m.add(a, b, mask)
        };
        if k == 2 {
            for f in 0..2 {
                if want[f] {
                    out[f] = unpack(&mut m, rows[0], rows[1], chunk, f == 1);
                }
            }
        } else {
            for high in 0..2 {
                if !want[2 * high] && !want[2 * high + 1] {
                    continue;
                }
                let x = unpack(&mut m, rows[0], rows[1], chunk, high == 1);
                let y = unpack(&mut m, rows[2], rows[3], chunk, high == 1);
                for odd in 0..2 {
                    if want[2 * high + odd] {
                        out[2 * high + odd] = unpack(&mut m, x, y, 2 * chunk, odd == 1);
                    }
                }
            }
        }
        return Mesh { steps: m.steps, out };
    }
    for f in 0..k {
        if want[f] {
            let from: Vec<(usize, u32)> = (0..n).map(|i| place(f, i)).collect();
            out[f] = m.pick(&from).expect("fields of one structure never share a lane");
        }
    }
    Mesh { steps: m.steps, out }
}

/// From one vector per field, `k` consecutive vectors.
pub fn join(k: usize, n: u32) -> Mesh {
    let mut m = Maker { inputs: k, n, steps: Vec::new() };
    let mut out = Vec::with_capacity(k);
    let zip = |m: &mut Maker, a: usize, b: usize, unit: u32, high: bool| {
        let half = if high { n / 2 } else { 0 };
        let mask = (0..n)
            .map(|l| {
                let (u, i) = (l / unit, l % unit);
                half + (u / 2) * unit + i + if u % 2 == 1 { n } else { 0 }
            })
            .collect();
        m.add(a, b, mask)
    };
    if k == 2 {
        out = vec![zip(&mut m, 0, 1, 1, false), zip(&mut m, 0, 1, 1, true)];
    } else if k == 4 && n >= 4 {
        for high in [false, true] {
            let (x, y) = (zip(&mut m, 0, 1, 1, high), zip(&mut m, 2, 3, 1, high));
            out.push(zip(&mut m, x, y, 2, false));
            out.push(zip(&mut m, x, y, 2, true));
        }
    } else if n >= 4 {
        // Three: each field goes where it will be in some vector, then blends.
        let rows: Vec<usize> = (0..k as u32)
            .map(|f| {
                let mut mask = vec![0; n as usize];
                for e in 0..n {
                    mask[((k as u32 * e + f) % n) as usize] = e;
                }
                m.add(f as usize, f as usize, mask)
            })
            .collect();
        for r in 0..k as u32 {
            let from: Vec<(usize, u32)> = (0..n).map(|l| (rows[((r * n + l) % k as u32) as usize], l)).collect();
            out.push(m.pick(&from).unwrap());
        }
    } else {
        for r in 0..k as u32 {
            let from: Vec<(usize, u32)> =
                (0..n).map(|l| (((r * n + l) % k as u32) as usize, (r * n + l) / k as u32)).collect();
            out.push(m.pick(&from).unwrap());
        }
    }
    Mesh { steps: m.steps, out }
}

impl Mesh {
    /// Of 128-bit operations.
    pub fn cost(&self, cost: &Cost, bits: u32) -> i32 {
        self.steps.iter().map(|s| step_cost(cost, s, bits)).sum()
    }
}

fn step_cost(cost: &Cost, s: &Step, bits: u32) -> i32 {
    let n = s.mask.len() as u32;
    let lanes = || s.mask.iter().enumerate().filter(|m| *m.1 != ANY).map(|(i, &m)| (i as u32, m));
    if lanes().all(|(i, m)| m % n == i) {
        // A blend.
        return match bits {
            64 => 2,
            16 | 32 if cost.sse41() => 2,
            32 => 4,
            _ if cost.sse41() => 5,
            _ => 6,
        };
    }
    if s.a == s.b {
        return if bits >= 32 || cost.ssse3() { 2 } else if bits == 16 { 6 } else { 12 };
    }
    let zip = |unit: u32, half: u32| {
        lanes().all(|(l, m)| m == half + (l / unit / 2) * unit + l % unit + if l / unit % 2 == 1 { n } else { 0 })
    };
    let mut unit = 1;
    while unit < n {
        if zip(unit, 0) || zip(unit, n / 2) {
            return 2;
        }
        unit *= 2;
    }
    match bits {
        64 => 2,
        // Two lanes of each, in order: shufps.
        32 if lanes().all(|(i, m)| (m >= n) == (i >= n / 2)) => 2,
        32 => 4,
        _ if cost.ssse3() => 6,
        _ => 14,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn run(m: &Mesh, inputs: Vec<Vec<u32>>) -> Vec<Vec<u32>> {
        let mut v = inputs;
        for s in &m.steps {
            let n = v[s.a].len() as u32;
            let r = s.mask.iter().map(|&l| if l == ANY { 999 } else if l < n { v[s.a][l as usize] } else { v[s.b][(l - n) as usize] }).collect();
            v.push(r);
        }
        m.out.iter().map(|&o| if o == usize::MAX { Vec::new() } else { v[o].clone() }).collect()
    }

    #[test]
    fn both_ways() {
        for k in 2..=4usize {
            for n in [2u32, 4, 8, 16] {
                let rows: Vec<Vec<u32>> = (0..k as u32).map(|r| (0..n).map(|l| r * n + l).collect()).collect();
                let cols: Vec<Vec<u32>> = (0..k as u32).map(|f| (0..n).map(|i| f + i * k as u32).collect()).collect();
                assert_eq!(run(&split(k, n, &vec![true; k]), rows.clone()), cols, "split {k} {n}");
                assert_eq!(run(&join(k, n), cols.clone()), rows, "join {k} {n}");
                let one = run(&split(k, n, &(0..k).map(|f| f == 1).collect::<Vec<_>>()), rows);
                assert_eq!(one[1], cols[1]);
            }
        }
        let v3 = Cost::new(zeus_ir::Feat::V3);
        assert_eq!(split(4, 4, &[true; 4]).cost(&v3, 32), 16);
        assert_eq!(split(2, 4, &[true; 2]).steps.len(), 4);
        assert_eq!(join(4, 16).cost(&v3, 8), 16);
        assert!(split(3, 16, &[true; 3]).cost(&v3, 8) <= 36);
    }
}
