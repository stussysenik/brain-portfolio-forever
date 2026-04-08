import { test, expect } from '@playwright/test';

test.describe('Mission Control E2E', () => {
  test('should successfully send a query and receive a response', async ({ page }) => {
    // Go to the local dev server
    await page.goto('http://localhost:5173');

    // Wait for the input to be ready
    const input = page.locator('input[placeholder="INPUT MISSION DIRECTIVE..."]');
    await expect(input).toBeVisible();

    // Type a query
    await input.fill('What is your architecture?');
    await input.press('Enter');

    // Wait for the response container to appear
    const responseHeader = page.locator('.response-header');
    await expect(responseHeader).toBeVisible({ timeout: 15000 });

    // Check for actual content in the response body
    const responseBody = page.locator('.response-body');
    await expect(responseBody).not.toBeEmpty();
    
    // Verify it saved to history (check the sidebar)
    const historyItem = page.locator('.history-item').first();
    await expect(historyItem).toBeVisible();
  });
});
