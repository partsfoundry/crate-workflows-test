//! A fixture crate: enough crate to run every gate against, and nothing more.
//!
//! One function with two visible behaviors (clamped, exact), tests that pin both, and one Kani
//! harness whose falsification patch shows what breaks the property. The selftest workflow runs
//! every reusable workflow against this crate; if a gate cannot pass here, it is broken, and no
//! crate repository should be finding that out.

#![cfg_attr(doctest, doc = include_str!("../README.md"))]

/// A temporary public item for the release names gate exercise.
pub struct UnratifiedNameProbe;

/// Adds two percentages, saturating at 100.
///
/// Each argument may be any `u8`, including a value above 100; neither is checked against 100.
/// The result is the exact sum when the sum is below 100, and 100 when the sum is 100 or above
/// (up to `255 + 255`, which overflows `u8`). Every pair of `u8` arguments gives a result in
/// `0..=100`.
///
/// ```
/// assert_eq!(crate_workflows_test::saturating_add_percent(60, 60), 100);
/// assert_eq!(crate_workflows_test::saturating_add_percent(30, 40), 70);
/// assert_eq!(crate_workflows_test::saturating_add_percent(50, 50), 100);
/// assert_eq!(crate_workflows_test::saturating_add_percent(150, 0), 100);
/// ```
///
/// The result must be used: dropping it gives an `unused_must_use` warning.
///
/// ```compile_fail
/// #![deny(unused_must_use)]
/// crate_workflows_test::saturating_add_percent(30, 40);
/// ```
#[must_use]
pub const fn saturating_add_percent(a: u8, b: u8) -> u8 {
    let sum = a.saturating_add(b);
    if sum > 100 { 100 } else { sum }
}

#[cfg(kani)]
mod proofs;

#[cfg(test)]
mod tests {
    use crate::saturating_add_percent;

    #[test]
    fn saturates_at_one_hundred() {
        assert_eq!(saturating_add_percent(60, 60), 100);
        // The edge: a sum of exactly 100 passes through, and a sum of 101 clamps.
        assert_eq!(saturating_add_percent(50, 50), 100);
        assert_eq!(saturating_add_percent(50, 51), 100);
        // The saturating add, not only the clamp: 200 + 100 and 255 + 255 overflow u8 first.
        assert_eq!(saturating_add_percent(200, 100), 100);
        assert_eq!(saturating_add_percent(255, 255), 100);
    }

    #[test]
    fn exact_sum_passes_through() {
        assert_eq!(saturating_add_percent(30, 40), 70);
        assert_eq!(saturating_add_percent(0, 0), 0);
    }

    const SATURATING_IN_CONST: u8 = saturating_add_percent(60, 60);
    const EXACT_IN_CONST: u8 = saturating_add_percent(30, 40);

    #[test]
    fn usable_in_a_const_item() {
        assert_eq!(SATURATING_IN_CONST, 100);
        assert_eq!(EXACT_IN_CONST, 70);
    }
}
