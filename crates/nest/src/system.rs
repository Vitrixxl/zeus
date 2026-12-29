//! Small systems of integer linear constraints, answered by tightening the bounds of each variable until nothing moves, then by
//! eliminating the variables one by one (Fourier and Motzkin). "No" is certain; "maybe" may be wrong. On subscripts this is at least
//! as precise as the GCD, SIV and Banerjee tests put together, and it takes several subscripts and triangular bounds at once.

/// Past this, a bound is no bound.
pub const FAR: i64 = 1 << 50;

#[derive(Clone, Debug, Default)]
pub struct System {
    pub vars: Vec<(i64, i64)>,
    pub cons: Vec<Con>,
}

/// `lo <= Σ coef * var <= hi`
#[derive(Clone, Debug)]
pub struct Con {
    pub terms: Vec<(u32, i64)>,
    pub lo: i64,
    pub hi: i64,
}

impl System {
    pub fn add(&mut self, mut terms: Vec<(u32, i64)>, lo: i64, hi: i64) {
        terms.sort_unstable_by_key(|t| t.0);
        let mut out: Vec<(u32, i64)> = Vec::with_capacity(terms.len());
        for (v, c) in terms {
            match out.last_mut() {
                Some(l) if l.0 == v => l.1 += c,
                _ => out.push((v, c)),
            }
        }
        out.retain(|t| t.1 != 0);
        self.cons.push(Con { terms: out, lo, hi });
    }

    /// Could all of this hold, with these further bounds on some variables?
    pub fn feasible(&self, extra: &[(u32, i64, i64)], scratch: &mut Vec<(i64, i64)>) -> bool {
        self.tighten(extra, scratch) && self.eliminate(scratch)
    }

    /// With the bounds found so far. Each row is `Σ coef * var <= bound`.
    fn eliminate(&self, bounds: &[(i64, i64)]) -> bool {
        let n = bounds.len();
        if n > 24 {
            return true;
        }
        type Row = (Vec<i64>, i64);
        // Divides by what is common, rounds, and keeps the strictest of the rows that say the same thing. False: contradiction.
        fn put(rows: &mut Vec<Row>, mut r: Row) -> bool {
            let g = r.0.iter().fold(0i64, |g, &c| gcd(g, c.abs()));
            if g == 0 {
                return r.1 >= 0;
            }
            r.0.iter_mut().for_each(|c| *c /= g);
            r.1 = r.1.div_euclid(g);
            match rows.iter_mut().find(|x| x.0 == r.0) {
                Some(x) => x.1 = x.1.min(r.1),
                None => rows.push(r),
            }
            true
        }
        let mut rows: Vec<Row> = Vec::new();
        for c in &self.cons {
            // Variables that can only have one value leave right away.
            let mut v = vec![0; n];
            let mut k = 0i64;
            for &(x, a) in &c.terms {
                let (l, h) = bounds[x as usize];
                if l == h { k += a * l } else { v[x as usize] = a }
            }
            if c.hi < FAR && !put(&mut rows, (v.clone(), c.hi - k)) {
                return false;
            }
            if c.lo > -FAR && !put(&mut rows, (v.iter().map(|a| -a).collect(), k - c.lo)) {
                return false;
            }
        }
        for (x, &(l, h)) in bounds.iter().enumerate() {
            if l == h || !rows.iter().any(|r| r.0[x] != 0) {
                continue;
            }
            let mut v = vec![0; n];
            v[x] = 1;
            if h < FAR && !put(&mut rows, (v.clone(), h)) {
                return false;
            }
            v[x] = -1;
            if l > -FAR && !put(&mut rows, (v, -l)) {
                return false;
            }
        }
        loop {
            // The variable that makes the fewest new rows.
            let mut best = None;
            for x in 0..n {
                let up = rows.iter().filter(|r| r.0[x] > 0).count();
                let down = rows.iter().filter(|r| r.0[x] < 0).count();
                if up + down > 0 && best.is_none_or(|(_, c)| up * down < c) {
                    best = Some((x, up * down));
                }
            }
            let Some((x, made)) = best else { return true };
            if made > 150 {
                return true;
            }
            let (with, without): (Vec<Row>, Vec<Row>) = rows.into_iter().partition(|r| r.0[x] != 0);
            rows = without;
            for a in with.iter().filter(|r| r.0[x] > 0) {
                for b in with.iter().filter(|r| r.0[x] < 0) {
                    let (p, q) = (a.0[x], -b.0[x]);
                    let g = gcd(p, q);
                    let (p, q) = (p / g, q / g);
                    // q * a + p * b, exactly or not at all.
                    let mix = |s: i64, t: i64| s.checked_mul(q)?.checked_add(t.checked_mul(p)?);
                    let row: Option<Vec<i64>> = a.0.iter().zip(&b.0).map(|(&s, &t)| mix(s, t)).collect();
                    if let (Some(row), Some(k)) = (row, mix(a.1, b.1))
                        && !put(&mut rows, (row, k))
                    {
                        return false;
                    }
                }
            }
        }
    }

    fn tighten(&self, extra: &[(u32, i64, i64)], scratch: &mut Vec<(i64, i64)>) -> bool {
        scratch.clear();
        scratch.extend_from_slice(&self.vars);
        for &(v, lo, hi) in extra {
            let b = &mut scratch[v as usize];
            *b = (b.0.max(lo), b.1.min(hi));
            if b.0 > b.1 {
                return false;
            }
        }
        for _ in 0..12 {
            let mut moved = false;
            for c in &self.cons {
                // Bounds of the whole sum, counting the infinite parts apart.
                let (mut min, mut max) = (0i128, 0i128);
                let (mut free_min, mut free_max) = (0, 0);
                for &(v, k) in &c.terms {
                    let (l, h) = scratch[v as usize];
                    let (a, b) = if k > 0 { (l, h) } else { (h, l) };
                    if a.abs() >= FAR { free_min += 1 } else { min += a as i128 * k as i128 }
                    if b.abs() >= FAR { free_max += 1 } else { max += b as i128 * k as i128 }
                }
                if free_min == 0 && min > c.hi as i128 || free_max == 0 && max < c.lo as i128 {
                    return false;
                }
                for &(v, k) in &c.terms {
                    let (l, h) = scratch[v as usize];
                    let (a, b) = if k > 0 { (l, h) } else { (h, l) };
                    // k * v <= hi - (min of the others), and k * v >= lo - (max of the others).
                    let own_min = a.abs() >= FAR;
                    let own_max = b.abs() >= FAR;
                    let (mut nl, mut nh) = (l, h);
                    if c.hi < FAR && free_min == own_min as i32 {
                        let room = c.hi as i128 - (min - if own_min { 0 } else { a as i128 * k as i128 });
                        if k > 0 {
                            nh = nh.min(clamp(room.div_euclid(k as i128)));
                        } else {
                            // v >= room / k, rounded up.
                            nl = nl.max(clamp(-(room.div_euclid(-k as i128))));
                        }
                    }
                    if c.lo > -FAR && free_max == own_max as i32 {
                        let need = c.lo as i128 - (max - if own_max { 0 } else { b as i128 * k as i128 });
                        if k > 0 {
                            nl = nl.max(clamp(-((-need).div_euclid(k as i128))));
                        } else {
                            nh = nh.min(clamp((-need).div_euclid(-k as i128)));
                        }
                    }
                    if nl > nh {
                        return false;
                    }
                    if (nl, nh) != (l, h) {
                        scratch[v as usize] = (nl, nh);
                        moved = true;
                        // The sums change with it.
                        let (na, nb) = if k > 0 { (nl, nh) } else { (nh, nl) };
                        if a.abs() >= FAR {
                            if na.abs() < FAR {
                                free_min -= 1;
                                min += na as i128 * k as i128;
                            }
                        } else {
                            min += (na - a) as i128 * k as i128;
                        }
                        if b.abs() >= FAR {
                            if nb.abs() < FAR {
                                free_max -= 1;
                                max += nb as i128 * k as i128;
                            }
                        } else {
                            max += (nb - b) as i128 * k as i128;
                        }
                    }
                }
            }
            if !moved {
                break;
            }
        }
        true
    }
}

fn gcd(mut a: i64, mut b: i64) -> i64 {
    while b != 0 {
        (a, b) = (b, a % b);
    }
    a
}

fn clamp(v: i128) -> i64 {
    v.clamp(-(FAR as i128), FAR as i128) as i64
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn against_brute_force() {
        // Two variables and a distance: compare "no" with an exhaustive search; "maybe" must cover every solution.
        let mut seed = 7u32;
        let mut next = |n: i64| {
            seed ^= seed << 13;
            seed ^= seed >> 17;
            seed ^= seed << 5;
            (seed as i64) % (2 * n + 1) - n
        };
        let (mut no, mut wrong_maybe) = (0, 0);
        for _ in 0..3000 {
            let mut s = System { vars: vec![(0, 6), (0, 6), (-6, 6)], cons: Vec::new() };
            let mut rows = Vec::new();
            for _ in 0..2 {
                let (a, b, c, k) = (next(4), next(4), next(4), next(9));
                rows.push((a, b, c, k));
                s.add(vec![(0, a), (1, b), (2, c)], k, k + 1);
            }
            let mut real = false;
            for x in 0..=6 {
                for y in 0..=6 {
                    for z in -6..=6 {
                        real |= rows.iter().all(|&(a, b, c, k)| (k..=k + 1).contains(&(a * x + b * y + c * z)));
                    }
                }
            }
            let got = s.feasible(&[], &mut Vec::new());
            assert!(got || !real);
            no += !got as i32;
            wrong_maybe += (got && !real) as i32;
        }
        assert!(no > 200 && wrong_maybe < 250, "{no} {wrong_maybe}");
    }

    #[test]
    fn separates_rows_and_columns() {
        // 1760 di + 8 dj = 0 with |dj| < 220, di >= 1.
        let mut s = System { vars: vec![(0, 179), (-219, 219)], cons: Vec::new() };
        s.add(vec![(0, 1760), (1, 8)], 0, 0);
        assert!(!s.feasible(&[(0, 1, FAR)], &mut Vec::new()));
        assert!(s.feasible(&[], &mut Vec::new()));
    }
}
