"""
Base scraper class with common functionality for retail product scraping.
"""

import time
import json
from abc import ABC, abstractmethod
from typing import List, Dict, Optional
from fake_useragent import UserAgent
from tenacity import retry, stop_after_attempt, wait_exponential
import requests
from bs4 import BeautifulSoup


class Product:
    """Data class for product information."""

    def __init__(self):
        self.name: str = ""
        self.url: str = ""
        self.price: str = ""
        self.sale_price: Optional[str] = None
        self.image_url: str = ""
        self.images: List[str] = []
        self.description: str = ""
        self.sizes: List[str] = []
        self.colors: List[str] = []
        self.category: str = ""
        self.sku: str = ""
        self.in_stock: bool = True
        self.rating: Optional[float] = None
        self.review_count: Optional[int] = None

    def to_dict(self) -> Dict:
        """Convert product to dictionary."""
        return {
            'name': self.name,
            'url': self.url,
            'price': self.price,
            'sale_price': self.sale_price,
            'image_url': self.image_url,
            'all_images': self.images,
            'description': self.description,
            'sizes': self.sizes,
            'colors': self.colors,
            'category': self.category,
            'sku': self.sku,
            'in_stock': self.in_stock,
            'rating': self.rating,
            'review_count': self.review_count
        }

    def __repr__(self):
        return f"Product(name='{self.name}', price={self.price}, url={self.url})"


class BaseScraper(ABC):
    """Base scraper class with common scraping functionality."""

    def __init__(self, base_url: str, delay: float = 1.0):
        """
        Initialize the scraper.

        Args:
            base_url: Base URL of the website
            delay: Delay between requests in seconds
        """
        self.base_url = base_url.rstrip('/')
        self.delay = delay
        self.ua = UserAgent()
        self.session = requests.Session()
        self.products: List[Product] = []

    def get_headers(self) -> Dict[str, str]:
        """Get random user agent headers."""
        return {
            'User-Agent': self.ua.random,
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
            'Accept-Language': 'en-US,en;q=0.5',
            'Accept-Encoding': 'gzip, deflate, br',
            'Connection': 'keep-alive',
            'Upgrade-Insecure-Requests': '1',
        }

    @retry(stop=stop_after_attempt(3), wait=wait_exponential(multiplier=1, min=2, max=10))
    def fetch_page(self, url: str) -> Optional[BeautifulSoup]:
        """
        Fetch a page with retry logic.

        Args:
            url: URL to fetch

        Returns:
            BeautifulSoup object or None if failed
        """
        try:
            response = self.session.get(
                url,
                headers=self.get_headers(),
                timeout=30
            )
            response.raise_for_status()
            time.sleep(self.delay)
            return BeautifulSoup(response.content, 'lxml')
        except Exception as e:
            print(f"Error fetching {url}: {str(e)}")
            raise

    @abstractmethod
    def get_product_listing_urls(self) -> List[str]:
        """
        Get all product listing page URLs.

        Returns:
            List of URLs to scrape
        """
        pass

    @abstractmethod
    def extract_products_from_listing(self, soup: BeautifulSoup, page_url: str) -> List[Product]:
        """
        Extract product information from a listing page.

        Args:
            soup: BeautifulSoup object of the page
            page_url: URL of the current page

        Returns:
            List of Product objects
        """
        pass

    @abstractmethod
    def extract_product_details(self, product: Product) -> Product:
        """
        Extract detailed information from a product page.

        Args:
            product: Product object with basic info

        Returns:
            Product object with detailed info
        """
        pass

    def scrape(self, include_details: bool = True) -> List[Product]:
        """
        Main scraping method.

        Args:
            include_details: Whether to scrape individual product pages

        Returns:
            List of Product objects
        """
        print(f"Starting scrape of {self.base_url}...")

        # Get all listing URLs
        listing_urls = self.get_product_listing_urls()
        print(f"Found {len(listing_urls)} listing pages to scrape")

        # Scrape each listing page
        for i, url in enumerate(listing_urls, 1):
            print(f"Scraping listing page {i}/{len(listing_urls)}: {url}")
            try:
                soup = self.fetch_page(url)
                if soup:
                    products = self.extract_products_from_listing(soup, url)
                    self.products.extend(products)
                    print(f"  Found {len(products)} products on this page")
            except Exception as e:
                print(f"  Failed to scrape listing page: {str(e)}")
                continue

        print(f"\nTotal products found: {len(self.products)}")

        # Optionally scrape individual product pages for details
        if include_details and self.products:
            print("\nFetching detailed product information...")
            for i, product in enumerate(self.products, 1):
                try:
                    print(f"  Scraping product {i}/{len(self.products)}: {product.name}")
                    self.extract_product_details(product)
                except Exception as e:
                    print(f"    Failed to scrape product details: {str(e)}")
                    continue

        return self.products

    def save_results(self, filename: str = 'products.json'):
        """
        Save scraped products to a JSON file.

        Args:
            filename: Output filename
        """
        data = [p.to_dict() for p in self.products]
        with open(filename, 'w', encoding='utf-8') as f:
            json.dump(data, f, indent=2, ensure_ascii=False)
        print(f"\nSaved {len(self.products)} products to {filename}")
