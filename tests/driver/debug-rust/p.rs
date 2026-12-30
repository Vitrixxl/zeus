use std::collections::HashMap;
struct Shop {
    stock: HashMap<String, Vec<u32>>,
}
impl Shop {
    fn price(&self, name: &str, day: usize) -> u32 {
        self.stock.get(name).map(|p| p[day]).unwrap()
    }
}
#[inline(never)]
fn visit(shop: &Shop, days: &[usize]) -> u32 {
    days.iter().map(|&d| shop.price("tea", d)).sum()
}
fn main() {
    let mut shop = Shop { stock: HashMap::new() };
    shop.stock.insert("tea".into(), vec![1, 2, 3]);
    let days: Vec<usize> = (0..std::env::args().count() + 3).collect();
    println!("{}", visit(&shop, &days));
}
