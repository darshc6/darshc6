"""
Scraper for Lululemon (lululemon.com) retail products.
"""

import re
import json
from typing import List, Optional
from bs4 import BeautifulSoup
from scraper_base import BaseScraper, Product


class LululemonScraper(BaseScraper):
    """Scraper specifically designed for Lululemon website."""

    def __init__(self, delay: float = 1.5):
        super().__init__('https://shop.lululemon.com', delay)
        # Lululemon requires specific headers
        self.country_code = 'us'

    def get_headers(self):
        """Override to add Lululemon-specific headers."""
        headers = super().get_headers()
        headers.update({
            'Accept': 'application/json, text/plain, */*',
            'Referer': 'https://shop.lululemon.com/',
        })
        return headers

    def get_product_listing_urls(self) -> List[str]:
        """
        Get all product listing URLs from Lululemon.

        Returns:
            List of category URLs
        """
        urls = []

        # Lululemon USA categories
        categories = [
            # Women's
            '/c/women/_/N-8r6',
            '/c/women-pants/_/N-8vs',
            '/c/women-leggings/_/N-8ri',
            '/c/women-sports-bras/_/N-8s7',
            '/c/womens-tops/_/N-8tj',
            '/c/womens-shorts/_/N-8sh',
            '/c/womens-dresses-and-jumpsuits/_/N-8t4',
            '/c/womens-jackets-and-hoodies/_/N-8we',
            '/c/womens-bags/_/N-8vy',
            # Men's
            '/c/men/_/N-1z0xcmk',
            '/c/men-pants/_/N-1z0xcuv',
            '/c/mens-shorts/_/N-8zh',
            '/c/mens-tops/_/N-8yx',
            '/c/mens-jackets-and-hoodies/_/N-8z1',
            '/c/mens-bags/_/N-8z5',
            # Accessories
            '/c/accessories/_/N-8z6',
            # What's New
            '/c/whats-new/_/N-1z0xcmkZ1z0y3mh',
        ]

        for category in categories:
            # Base category URL
            url = f"{self.base_url}{category}"
            urls.append(url)

            # Lululemon typically uses pagination with Nao parameter
            # We'll try to detect the number of products and calculate pages
            try:
                soup = self.fetch_page(url)
                if soup:
                    # Look for product count or pagination
                    # Lululemon shows about 36-48 products per page
                    # Try to find total count from JSON or page
                    scripts = soup.find_all('script')
                    for script in scripts:
                        if script.string and 'totalProducts' in script.string:
                            try:
                                match = re.search(r'"totalProducts":(\d+)', script.string)
                                if match:
                                    total = int(match.group(1))
                                    per_page = 48
                                    pages = (total // per_page) + (1 if total % per_page else 0)

                                    for page in range(1, min(pages, 20)):  # Limit to 20 pages
                                        offset = page * per_page
                                        urls.append(f"{url}?Nao={offset}")
                                    break
                            except:
                                continue
            except Exception as e:
                print(f"Error getting pagination for {category}: {str(e)}")

        return urls

    def extract_products_from_listing(self, soup: BeautifulSoup, page_url: str) -> List[Product]:
        """
        Extract products from Lululemon listing page.

        Args:
            soup: BeautifulSoup object
            page_url: URL of the listing page

        Returns:
            List of Product objects
        """
        products = []

        # Lululemon often embeds product data in JavaScript
        scripts = soup.find_all('script')
        for script in scripts:
            if not script.string:
                continue

            # Look for product data in window.__INITIAL_STATE__ or similar
            if 'window.__INITIAL_STATE__' in script.string or 'productData' in script.string:
                try:
                    # Try to extract JSON data
                    text = script.string

                    # Remove the variable assignment
                    text = re.sub(r'window\.__INITIAL_STATE__\s*=\s*', '', text)
                    text = re.sub(r';\s*$', '', text)

                    # Try to parse JSON
                    data = json.loads(text)

                    # Navigate through the data structure
                    if isinstance(data, dict):
                        # Look for products in various possible locations
                        product_list = (
                            data.get('products', []) or
                            data.get('productData', {}).get('products', []) or
                            data.get('results', [])
                        )

                        for item in product_list:
                            product = self._parse_lululemon_product(item)
                            if product:
                                products.append(product)

                except Exception as e:
                    print(f"    Error parsing embedded JSON: {str(e)}")
                    continue

        # If no products found in JS, try HTML parsing
        if not products:
            product_cards = soup.find_all(['div', 'article'], class_=re.compile(r'product|grid-tile'))

            for card in product_cards:
                try:
                    product = Product()

                    # Find product link
                    link = card.find('a', href=True)
                    if link:
                        product.url = link['href']
                        if not product.url.startswith('http'):
                            product.url = self.base_url + product.url

                    # Find product name
                    name_elem = card.find(['h3', 'h2', 'div'], class_=re.compile(r'title|name|product'))
                    if name_elem:
                        product.name = name_elem.get_text(strip=True)

                    # Find price
                    price_elem = card.find(class_=re.compile(r'price'))
                    if price_elem:
                        product.price = price_elem.get_text(strip=True)

                    # Find image
                    img = card.find('img')
                    if img:
                        product.image_url = img.get('src', '') or img.get('data-src', '')

                    # Try to get SKU from data attributes
                    product.sku = card.get('data-product-id', '') or card.get('data-sku', '')

                    if product.name and product.url:
                        products.append(product)

                except Exception as e:
                    print(f"    Error parsing product card: {str(e)}")
                    continue

        return products

    def _parse_lululemon_product(self, data: dict) -> Optional[Product]:
        """
        Parse Lululemon product data from JSON.

        Args:
            data: Product data dictionary

        Returns:
            Product object or None
        """
        try:
            product = Product()

            product.name = data.get('name', '') or data.get('displayName', '')
            product.sku = data.get('productId', '') or data.get('sku', '')

            # URL
            url = data.get('pdpUrl', '') or data.get('url', '')
            if url and not url.startswith('http'):
                product.url = self.base_url + url
            else:
                product.url = url

            # Price
            price_data = data.get('price', {})
            if isinstance(price_data, dict):
                product.price = str(price_data.get('markdown', '') or price_data.get('full', ''))
                if price_data.get('markdown') and price_data.get('full'):
                    product.sale_price = str(price_data.get('markdown'))
                    product.price = str(price_data.get('full'))
            elif isinstance(price_data, (int, float, str)):
                product.price = str(price_data)

            # Images
            images = data.get('images', [])
            if images:
                if isinstance(images, list):
                    product.images = [img.get('mainCarousel', {}).get('media', '') if isinstance(img, dict) else img
                                    for img in images]
                    product.images = [img for img in product.images if img]
                    if product.images:
                        product.image_url = product.images[0]
                elif isinstance(images, dict):
                    img_url = images.get('mainCarousel', {}).get('media', '')
                    if img_url:
                        product.image_url = img_url
                        product.images = [img_url]

            # Description
            product.description = data.get('description', '') or data.get('marketingDescription', '')

            # Colors
            swatches = data.get('swatches', [])
            if swatches:
                product.colors = [s.get('swatchAlt', '') or s.get('colorName', '')
                                for s in swatches if isinstance(s, dict)]

            # Sizes
            sizes = data.get('sizes', [])
            if sizes:
                product.sizes = [s.get('name', '') or s.get('size', '')
                               for s in sizes if isinstance(s, dict)]

            # Stock
            product.in_stock = data.get('inStock', True)

            # Rating
            rating_data = data.get('rating', {})
            if rating_data:
                product.rating = rating_data.get('average')
                product.review_count = rating_data.get('count')

            # Category
            product.category = data.get('category', '') or data.get('breadcrumb', '')

            if product.name:
                return product

        except Exception as e:
            print(f"      Error parsing Lululemon product data: {str(e)}")

        return None

    def extract_product_details(self, product: Product) -> Product:
        """
        Extract detailed information from Lululemon product page.

        Args:
            product: Product with basic info

        Returns:
            Product with detailed info
        """
        try:
            soup = self.fetch_page(product.url)
            if not soup:
                return product

            # Look for embedded product data
            scripts = soup.find_all('script')
            for script in scripts:
                if not script.string:
                    continue

                if 'product' in script.string.lower():
                    try:
                        # Try to find JSON-LD
                        if script.get('type') == 'application/ld+json':
                            data = json.loads(script.string)
                            if data.get('@type') == 'Product':
                                product.description = data.get('description', product.description)

                                offers = data.get('offers', {})
                                if offers:
                                    product.price = str(offers.get('price', product.price))
                                    product.in_stock = offers.get('availability', '').endswith('InStock')

                                if 'image' in data:
                                    images = data['image']
                                    if isinstance(images, list):
                                        product.images = images
                                    elif isinstance(images, str):
                                        product.images = [images]

                        # Try to find window.__INITIAL_STATE__ or similar
                        elif 'window.' in script.string:
                            # Extract product details from embedded JS
                            match = re.search(r'product["\']?\s*:\s*(\{.*?\}(?=\s*[,}]))', script.string, re.DOTALL)
                            if match:
                                try:
                                    product_data = json.loads(match.group(1))
                                    parsed = self._parse_lululemon_product(product_data)
                                    if parsed:
                                        # Update with more detailed info
                                        product.description = parsed.description or product.description
                                        product.images = parsed.images or product.images
                                        product.sizes = parsed.sizes or product.sizes
                                        product.colors = parsed.colors or product.colors
                                except:
                                    pass

                    except Exception as e:
                        continue

        except Exception as e:
            print(f"      Error extracting Lululemon product details: {str(e)}")

        return product
