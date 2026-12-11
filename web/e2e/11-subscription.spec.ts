import { expect, test } from "@playwright/test";
import { ACCOUNTS, signIn } from "./helpers";

/*
 * B2B billing: the plans are published on the home page; the SASA team agrees
 * a plan with each customer, whose administrator sees it under Your plan and
 * pays the monthly invoice.
 */

test.describe("quotes and agreed plans", () => {
  test("the plans are on the home page, and the old quote address leads to the team", async ({ page }) => {
    await page.goto("/#pricing");
    await expect(page.getByRole("heading", { name: "Simple, transparent plans from pilot to enterprise" })).toBeVisible();
    for (const plan of ["Pilot", "Professional", "Team", "Enterprise"]) {
      await expect(page.getByRole("heading", { level: 3, name: plan, exact: true })).toBeVisible();
    }
    await page.goto("/request-quote");
    await expect(page).toHaveURL(/\/#contact$/);
  });

  test("the customer's administrator sees the agreed plan and pays the invoice by mobile money", async ({ page }) => {
    await signIn(page, ACCOUNTS.projectAdmin);
    await page.goto("/subscription");
    await expect(page.getByRole("heading", { name: "Your plan" })).toBeVisible();
    await expect(page.getByText("per month").first()).toBeVisible();
    await expect(page.getByText("What your plan includes")).toBeVisible();
    await expect(page.getByText("Roles in your system")).toBeVisible();

    const pay = page.getByRole("button", { name: /^Pay / }).first();
    if (await pay.isVisible()) {
      await pay.click();
      await page.getByLabel(/Mobile money number/).fill("0712 345 678");
      await page.getByRole("dialog").getByRole("button", { name: /^Pay / }).click();
      await expect(page.getByText("Check your phone")).toBeVisible();
      await expect(page.getByText(/is paid\. Thank you\./)).toBeVisible({ timeout: 30_000 });
    }
  });

  test("the platform administrator manages customers and invoices", async ({ page }) => {
    await signIn(page, ACCOUNTS.admin);
    await page.goto("/billing");
    await expect(page.getByRole("heading", { name: "Customers & billing" })).toBeVisible();
    await expect(page.getByText(/per month/).first()).toBeVisible();
    await page.getByRole("tab", { name: "Invoices" }).click();
    await expect(page.getByText(/INV-/).first()).toBeVisible();
  });

  test("a field officer never sees billing", async ({ page }) => {
    await signIn(page, ACCOUNTS.fieldOfficer);
    await expect(page.getByRole("link", { name: "Customers & billing" })).toHaveCount(0);
    await expect(page.getByRole("link", { name: "Your plan" })).toHaveCount(0);
  });
});
