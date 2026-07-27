const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  
  try {
    console.log("Navigating to Search page...");
    await page.goto('http://localhost:5173/search');
    
    // Set a filter (e.g. reviewed only)
    console.log("Setting filters...");
    await page.check('input[type="checkbox"]'); // Just check the first checkbox (Has 3D structure or Swiss-Prot)
    
    console.log("Typing 'cobra' into autocomplete...");
    await page.fill('input[placeholder="Name, UniProt ID, etc."]', 'cobra');
    
    // Wait for dropdown to appear
    console.log("Waiting for suggestions...");
    await page.waitForSelector('.absolute.top-full li');
    
    console.log("Clicking the first suggestion...");
    await page.click('.absolute.top-full li:first-child');
    
    // Wait a brief moment for navigation
    await page.waitForTimeout(1000);
    
    const url = page.url();
    console.log("Current URL after click:", url);
    
    if (url.includes('/proteins/')) {
      console.log("SUCCESS: Navigated directly to protein page.");
    } else {
      console.log("FAILURE: Did not navigate to protein page. URL is:", url);
      process.exit(1);
    }
    
  } catch (err) {
    console.error("Test failed:", err);
    process.exit(1);
  } finally {
    await browser.close();
  }
})();
