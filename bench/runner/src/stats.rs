//! Medians and how far they can be trusted.

pub fn quantile(sorted: &[f64], q: f64) -> f64 {
    if sorted.is_empty() {
        return f64::NAN;
    }
    let x = q * (sorted.len() - 1) as f64;
    let (i, f) = (x as usize, x.fract());
    sorted[i] + if f > 0.0 { (sorted[i + 1] - sorted[i]) * f } else { 0.0 }
}

pub fn sorted(v: &[f64]) -> Vec<f64> {
    let mut v = v.to_vec();
    v.sort_by(|a, b| a.total_cmp(b));
    v
}

pub fn median(v: &[f64]) -> f64 {
    quantile(&sorted(v), 0.5)
}

/// Relative uncertainty of the median: half width of its ~95 % interval (1.57 IQR / sqrt n, as in box plot notches).
pub fn spread(v: &[f64]) -> f64 {
    if v.len() < 3 {
        return f64::INFINITY;
    }
    let s = sorted(v);
    1.57 * (quantile(&s, 0.75) - quantile(&s, 0.25)) / (s.len() as f64).sqrt() / quantile(&s, 0.5)
}

pub fn geomean(v: &[f64]) -> f64 {
    (v.iter().map(|x| x.ln()).sum::<f64>() / v.len() as f64).exp()
}
