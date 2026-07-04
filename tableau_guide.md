# Tableau Dashboard Development Guide

This guide provides step-by-step instructions for building the **Bank Loan Portfolio & Risk Analytics** dashboards in Tableau. It uses the dataset `bank_loans.csv` (which includes actual loan fields and Machine Learning predictions).

---

## 1. Connecting Data to Tableau
1. Open Tableau (Desktop or Public).
2. Under **Connect / To a File**, click **Text File** and select `bank_loans.csv`.
3. Go to the Sheet view. Ensure `Issue Date` is parsed as a **Date** type. If not, click the data type icon next to the field name and change it to **Date**.

---

## 2. Calculated Fields Reference
Create these calculated fields to power the KPI indicators and Good/Bad loan splits:

### Good vs. Bad Loan Flag
* **Name**: `Good vs Bad Loan`
* **Formula**:
  ```tableau
  IF [Loan Status] = 'Charged Off' THEN 'Bad Loan' ELSE 'Good Loan' END
  ```

### Good Loan Count
* **Name**: `Good Loan Count`
* **Formula**:
  ```tableau
  IF [Good vs Bad Loan] = 'Good Loan' THEN 1 ELSE 0 END
  ```

### Bad Loan Count
* **Name**: `Bad Loan Count`
* **Formula**:
  ```tableau
  IF [Good vs Bad Loan] = 'Bad Loan' THEN 1 ELSE 0 END
  ```

### Month-to-Date (MTD) Filter
*Since our synthetic dataset contains records for the year 2021, we define MTD as December 2021.*
* **Name**: `Is MTD`
* **Formula**:
  ```tableau
  IF MONTH([Issue Date]) = 12 AND YEAR([Issue Date]) = 2021 THEN TRUE ELSE FALSE END
  ```

### Previous Month-to-Date (PMTD) Filter
*Defined as November 2021.*
* **Name**: `Is PMTD`
* **Formula**:
  ```tableau
  IF MONTH([Issue Date]) = 11 AND YEAR([Issue Date]) = 2021 THEN TRUE ELSE FALSE END
  ```

---

## 3. Dashboard 1: Summary (KPI Dashboard)
The goal is to show the overall financial health of the loan book at a glance.

### Visual Elements:
1. **KPI Cards (Top Banner)**:
   * **Total Applications**: Use `CNT(Id)`. Drag `Is MTD` to details to show Month-over-Month (MoM) growth.
   * **Total Funded Amount**: Use `SUM(Loan Amount)`. Show current totals alongside MoM growth.
   * **Total Amount Received**: Use `SUM(Total Payment)`. Show current totals.
   * **Average Interest Rate**: Use `AVG(Int Rate)` formatted as percentage (`0.0%`).
   * **Average DTI**: Use `AVG(Dti)` formatted as percentage.
2. **Good vs. Bad Loan Summary Table**:
   * Drag `Good vs Bad Loan` to Rows.
   * Drag `CNT(Id)` (and calculate % of total), `SUM(Loan Amount)`, and `SUM(Total Payment)` to columns/text.
3. **Loan Status Grid (Detail Table)**:
   * Drag `Loan Status` to Rows.
   * Add Measures: `CNT(Id)` (Applications), `SUM(Loan Amount)` (Funded), `SUM(Total Payment)` (Received), `AVG(Int Rate)` (Interest Rate), `AVG(Dti)` (DTI).

---

## 4. Dashboard 2: Overview (Visual Trends & Machine Learning)
Focuses on tracking temporal growth, geographical concentrations, loan structures, and machine learning risk alignment.

### Visual Elements:
1. **Monthly Funding Trend (Line Chart)**:
   * **Columns**: `Issue Date` (formatted as Month).
   * **Rows**: `SUM(Loan Amount)`.
2. **Regional Analysis (State Map)**:
   * Double-click `Address State` to generate a map projection.
   * Drag `CNT(Id)` or `SUM(Loan Amount)` to **Color** (using a subtle, premium gradient like Teal or Slate-to-Blue).
3. **Loan Term Analysis (Donut/Bar Chart)**:
   * Split by `Term` (36 months vs. 60 months) showing funded amount percentages.
4. **Loan Purpose Analysis (Horizontal Bar Chart)**:
   * **Rows**: `Purpose`.
   * **Columns**: `SUM(Loan Amount)`. Sort in descending order to identify the main lending drivers (e.g., Debt Consolidation).
5. **Employment Length Breakdown (Horizontal Bar Chart)**:
   * **Rows**: `Emp Length` (Sorted sequentially from `< 1 year` to `10+ years`).
   * **Columns**: `CNT(Id)`.
6. **ML Risk Profile Analysis (Combo Chart)**:
   * Plot Credit `Grade` on Columns.
   * Dual-axis chart:
     * **Bar Chart**: `AVG(Default Probability)` showing the model's predicted risk score increasing from Grade A through G.
     * **Line Chart**: `AVG(Dti)` showing borrower debt loads across grades.

---

## 5. Dashboard 3: Details (Granular Table)
A user-facing search grid that allows portfolio managers to drill down into specific loans.

### Visual Elements:
1. **Details Table**:
   * Columns: `Id`, `Address State`, `Emp Title`, `Grade`, `Annual Income`, `Loan Amount`, `Int Rate`, `Dti`, `Loan Status`, `Default Probability`, `Risk Category`.
2. **Interactive Filters**:
   * Add dropdown filters for: `Address State`, `Grade`, `Purpose`, `Loan Status`, and `Risk Category` (ML prediction filter).
