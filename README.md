# Discount Strategy and Loss Risk: Central Region (Sample Superstore)

**Author:** Le Thi Thanh Thao  
**Period Covered:** 2023–2026 (Simulated Sample Superstore dataset; currency assumed to be USD)  
**Scope:** Central Region (`2,335` transaction lines across `1,310` products; out of `10,194` system-wide transaction lines)

## Overview
This project examines whether higher discount levels are associated with loss-making order lines in the **Central** region of the Sample Superstore dataset, and estimates how deep a discount each product group can absorb before becoming unprofitable. All findings are descriptive and associative rather than causal.

## Repository Structure
- `retail sale official.sql` — SQL Server script for data loading, control-total reconciliation, and validation (including resolving a `NULL` profit value at `Row_ID 9944`, worth `-$420`, so sales, profit, discount, and quantity totals match the source file).
- `retail salesss.qmd` — R Quarto script for Probit regression modeling, average marginal effects (AME), pre-discount value calculations, product-level break-even discount analysis, bootstrap confidence intervals, and non-parametric group comparisons.

## Methodology
1. **Data Validation & Reconciliation:** Verified row counts and reconciled `Sales`, `Profit`, `Discount`, and `Quantity` totals in SQL Server with strict decimal types for monetary fields.
2. **Loss Probability Modeling:** Estimated Probit models (`Loss = 1` when `Profit < 0`) using `Discount_pct`, mean-centered log pre-discount value (`Log_Gross_c`, where pre-discount value = `Sales / (1 - Discount)`), and `Category` (reference: `Furniture`), plus an interaction term (`Discount_pct * Log_Gross_c`) and sensitivity checks using post-discount sales and quantity.
3. **Break-Even Discount & Dispersion:** Computed product-level break-even discounts (`Profit / pre-discount value + Discount`, summarized by product median since 96% of multi-line products have within-product SD `< 0.01`), estimated 95% bootstrap confidence intervals for `P10` and the median, and compared categories using Kruskal-Wallis and pairwise Wilcoxon tests with Holm adjustment. Groups are evaluated alongside conventional markers (`n >= 30` products and `SD < 0.08`).

## Key Findings
- **Central Region Stands Out:** Central ranks 3rd in sales (`$503,170.67`) but has the lowest profit (`$39,865.31`, `13.6%` of total profit) and lowest profit margin (`7.92%`). It accounts for `35.9%` of system-wide losses (`$56,371.10` across `747` loss-making lines), with a loss-to-profit ratio of `58.58%` (vs. `17.17%–37.04%` in other regions) and the highest average discount (`24.1%`) and loss-line share (`31.99%`).
- **Step-Like Loss Risk:** Higher discounts are positively associated with loss probability (`AME ≈ +1.07` percentage points per `+1` percentage point discount, `p < 2e-16`), but empirical loss rates jump sharply across thresholds (`0%` for `0–10%` discount, `13.9%` at `20%`, and `91.8%–100%` from `30%` upward, except `61.5%` at `40%` where `n = 13`). Order-line size interaction is not statistically significant (`χ² = 1.7162`, `p = 0.1902`).
- **Category & Sub-Category Tolerance:** Break-even discounts differ significantly across categories (Kruskal-Wallis `χ² = 259.79`, `p < 2.2e-16`). *Office Supplies* has a median break-even discount of `46.0%` (`P10 = 25.0%`), ahead of *Technology* (`28.5%`, `P10 = 15.0%`) and *Furniture* (`26.0%`, `P10 = 11.0%`). At the sub-category level, *Tables* (`P10 = 10.6%`), *Bookcases* (`P10 = 10.0%`), and *Chairs* (`P10 = 11.0%`) are highly sensitive, whereas *Envelopes*, *Labels*, *Binders*, and *Paper* tolerate deeper discounts (`P10 ≈ 45–46%`, medians `47–48%`). Several sub-categories show wide dispersion and require item-level review.

## Recommendations
- Set tiered sub-category discount caps rather than a single flat limit, and apply strict approval controls to sensitive furniture groups (*Tables*, *Bookcases*, *Chairs*).
- Leverage higher-tolerance groups (*Envelopes*, *Labels*, *Binders*, *Paper*, and *Appliances*, *Art*) with appropriate guardrails, and apply line-level discounts on mixed orders.
- Review dispersed sub-categories (*Furnishings*, *Storage*, *Phones*, *Accessories*) at the individual product level, gather more data for small-sample sub-categories (*Supplies*, *Fasteners*, *Machines*, *Copiers*), and extend the analysis to West, East, and South.

## Limitations & Caveats
- Based on a simulated dataset and limited to the Central region; results are descriptive/associational rather than causal and should not be applied directly to live operations or other regions.
- Model fit metrics are evaluated on the training sample (Model 1' McFadden pseudo-R² ≈ `0.736`), and `AME` summarizes a non-linear, step-like pattern.
```[cite: 1]
