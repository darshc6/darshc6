"""
Selenium-based scraper for JavaScript-heavy retail sites.
"""

import time
import json
from typing import List, Optional
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException, NoSuchElementException
from webdriver_manager.chrome import ChromeDriverManager
from bs4 import BeautifulSoup
from scraper_base import Product


class SeleniumScraper:
    """
    Selenium-based scraper for sites that require JavaScript rendering.
    More robust but slower than requests-based scrapers.
    """

    def __init__(self, base_url: str, headless: bool = True, delay: float = 2.0):
        """
        Initialize Selenium scraper.

        Args:
            base_url: Base URL of the website
            headless: Run browser in headless mode
            delay: Delay between operations
        """
        self.base_url = base_url.rstrip('/')
        self.delay = delay
        self.driver = None
        self.headless = headless
        self.products: List[Product] = []

    def _setup_driver(self):
        """Set up Chrome WebDriver with optimal settings."""
        chrome_options = Options()

        if self.headless:
            chrome_options.add_argument('--headless')

        chrome_options.add_argument('--no-sandbox')
        chrome_options.add_argument('--disable-dev-shm-usage')
        chrome_options.add_argument('--disable-blink-features=AutomationControlled')
        chrome_options.add_experimental_option("excludeSwitches", ["enable-automation"])
        chrome_options.add_experimental_option('useAutomationExtension', False)
        chrome_options.add_argument('--window-size=1920,1080')
        chrome_options.add_argument('--user-agent=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36')

        service = Service(ChromeDriverManager().install())
        self.driver = webdriver.Chrome(service=service, options=chrome_options)
        self.driver.execute_script("Object.defineProperty(navigator, 'webdriver', {get: () => undefined})")

    def __enter__(self):
        """Context manager entry."""
        self._setup_driver()
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        """Context manager exit."""
        if self.driver:
            self.driver.quit()

    def fetch_page(self, url: str, wait_for: Optional[str] = None, timeout: int = 10) -> BeautifulSoup:
        """
        Fetch a page using Selenium.

        Args:
            url: URL to fetch
            wait_for: CSS selector to wait for (optional)
            timeout: Maximum wait time in seconds

        Returns:
            BeautifulSoup object of the rendered page
        """
        self.driver.get(url)
        time.sleep(self.delay)

        # Wait for specific element if provided
        if wait_for:
            try:
                WebDriverWait(self.driver, timeout).until(
                    EC.presence_of_element_located((By.CSS_SELECTOR, wait_for))
                )
            except TimeoutException:
                print(f"  Timeout waiting for element: {wait_for}")

        # Scroll to load lazy-loaded content
        self._scroll_page()

        # Get page source and create BeautifulSoup
        html = self.driver.page_source
        return BeautifulSoup(html, 'lxml')

    def _scroll_page(self):
        """Scroll page to trigger lazy loading."""
        try:
            # Scroll to bottom
            self.driver.execute_script("window.scrollTo(0, document.body.scrollHeight);")
            time.sleep(1)

            # Scroll back to top
            self.driver.execute_script("window.scrollTo(0, 0);")
            time.sleep(0.5)

            # Scroll to middle
            self.driver.execute_script("window.scrollTo(0, document.body.scrollHeight/2);")
            time.sleep(0.5)

        except Exception as e:
            print(f"  Error scrolling page: {str(e)}")

    def click_load_more(self, selector: str = 'button.load-more', max_clicks: int = 10) -> bool:
        """
        Click 'Load More' button multiple times to load all products.

        Args:
            selector: CSS selector for the load more button
            max_clicks: Maximum number of times to click

        Returns:
            True if successful
        """
        clicks = 0
        while clicks < max_clicks:
            try:
                button = WebDriverWait(self.driver, 5).until(
                    EC.element_to_be_clickable((By.CSS_SELECTOR, selector))
                )

                # Scroll to button
                self.driver.execute_script("arguments[0].scrollIntoView();", button)
                time.sleep(0.5)

                # Click
                button.click()
                clicks += 1
                print(f"  Clicked 'Load More' button ({clicks}/{max_clicks})")
                time.sleep(self.delay)

            except (TimeoutException, NoSuchElementException):
                print(f"  No more 'Load More' button found")
                break
            except Exception as e:
                print(f"  Error clicking load more: {str(e)}")
                break

        return clicks > 0

    def extract_all_scripts(self) -> List[dict]:
        """
        Extract all JSON-LD and embedded JSON data from the page.

        Returns:
            List of parsed JSON objects
        """
        data_list = []

        # Get all script tags
        scripts = self.driver.find_elements(By.TAG_NAME, 'script')

        for script in scripts:
            try:
                script_type = script.get_attribute('type')
                script_content = script.get_attribute('innerHTML')

                if not script_content:
                    continue

                # JSON-LD data
                if script_type == 'application/ld+json':
                    try:
                        data = json.loads(script_content)
                        data_list.append(data)
                    except:
                        continue

                # Window variables
                elif 'window.' in script_content or '__' in script_content:
                    # Try to extract JSON objects
                    import re
                    json_matches = re.findall(r'\{[^{}]*(?:\{[^{}]*\}[^{}]*)*\}', script_content)
                    for match in json_matches:
                        try:
                            data = json.loads(match)
                            if isinstance(data, dict):
                                data_list.append(data)
                        except:
                            continue

            except Exception as e:
                continue

        return data_list

    def close(self):
        """Close the browser."""
        if self.driver:
            self.driver.quit()
            self.driver = None
