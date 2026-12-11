import { expect, test } from "@playwright/test";
import { ACCOUNTS, signIn } from "./helpers";

/* The one-page public site, its three Get started forms, and the admin's list. */

test.describe("public site and enquiries", () => {
  test("the home page has every section of the site", async ({ page }) => {
    await page.goto("/");
    for (const heading of [
      "Keep important concerns and commitments from getting lost between records",
      "One connected platform for Stakeholder Intelligence, AI Voice Intake, and Compliance",
      "Built around the realities of project delivery",
      "Born from the realities of field delivery",
      "Simple, transparent plans from pilot to enterprise",
      "Frequently asked questions",
      "Prefer to speak with our team directly?",
    ]) {
      await expect(page.getByRole("heading", { level: 2, name: heading })).toBeVisible();
    }
    await expect(page.getByText("USD 20", { exact: true })).toBeVisible();
    await expect(page.getByText("customersuccess@sasacompliance.com").first()).toBeVisible();
  });

  test("the old pages lead to their sections, and the legal pages open", async ({ page }) => {
    for (const [path, hash] of [
      ["/platform", "#platform"],
      ["/pricing", "#pricing"],
      ["/book-demo", "#demo"],
      ["/register-interest", "#pilot"],
    ] as const) {
      await page.goto(path);
      await expect(page).toHaveURL(new RegExp(`/${hash}$`));
    }

    for (const [path, heading] of [
      ["/data-protection", "How SASA Protects Project and Stakeholder Data"],
      ["/privacy", "Privacy and website terms"],
    ] as const) {
      await page.goto(path);
      await expect(page.getByRole("heading", { level: 1 })).toContainText(heading);
    }
  });

  test("Request a Demo in the header opens the demo tab", async ({ page }) => {
    await page.goto("/");
    await page.getByRole("link", { name: "Request a Demo" }).first().click();
    await expect(page.getByRole("tab", { name: /Request a Demo|^Demo$/ })).toHaveAttribute("aria-selected", "true");
    await expect(page.getByLabel(/Phone number/)).toBeVisible();
  });

  test("the pilot form asks for the required fields, and for a company only from a company", async ({ page }) => {
    await page.goto("/#pilot");
    await page.getByRole("button", { name: "Join the Early Adopter Program" }).last().click();
    await expect(page.getByText("Enter your full name.")).toBeVisible();
    await expect(page.getByText("Choose at least one workflow.")).toBeVisible();

    await expect(page.getByLabel(/^Company/)).toHaveCount(0);
    await page.getByLabel(/Requester type/).selectOption("company");
    await expect(page.getByLabel(/^Company/)).toBeVisible();

    await page.getByLabel(/Full name/).fill("Neema Test");
    await page.getByLabel(/Email address/).fill("neema@example.com");
    await page.getByLabel(/^Company/).fill(`Pilot Org ${Date.now()}`);
    await page.getByRole("textbox", { name: "Project", exact: true }).fill("Arusha bypass");
    await page.getByLabel(/^Location/).fill("Arusha");
    await page.getByLabel(/interested as/).selectOption("contractor");
    await page.getByLabel("Grievance management").check();
    await page.getByRole("button", { name: "Join the Early Adopter Program" }).last().click();
    await expect(page.getByText(/Reference ENQ-/)).toBeVisible();
  });

  test("a demo request is received and reaches the administrator", async ({ page }) => {
    const organization = `Demo Org ${Date.now()}`;
    await page.goto("/#demo");
    await page.getByLabel(/Full name/).fill("Neema Test");
    await page.getByLabel(/Email address/).fill("neema@example.com");
    await page.getByLabel(/^Company/).fill(organization);
    await page.getByLabel(/interested as/).selectOption("project_client");
    await page.getByLabel("General platform overview").check();
    await page.getByRole("button", { name: "Request a Demo" }).last().click();
    await expect(page.getByText("Thanks for requesting a SASA demo.")).toBeVisible();
    await expect(page.getByText("Submitting this form does not confirm a booking.")).toBeVisible();

    await signIn(page, ACCOUNTS.admin);
    await page.goto("/enquiries");
    await expect(page.getByText(organization)).toBeVisible();
  });

  test("module updates need only an email address and a module", async ({ page }) => {
    await page.goto("/#updates");
    await page.getByLabel(/Email address/).fill(`updates.${Date.now()}@example.com`);
    await page.getByRole("button", { name: "Get Module Updates" }).click();
    await expect(page.getByText("Choose at least one module.")).toBeVisible();
    await page.getByLabel("Environmental Management").check();
    await page.getByRole("button", { name: "Get Module Updates" }).click();
    await expect(page.getByText("We'll email you about the modules you selected.")).toBeVisible();
  });
});
