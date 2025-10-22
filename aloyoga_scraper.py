"""
Scraper for Aloyoga (aloyoga.com) retail products.
"""

import re
import json
from typing import List, Optional
from bs4 import BeautifulSoup
from scraper_base import BaseScraper, Product


class AloyogaScraper(BaseScraper):
    """Scraper specifically designed for Aloyoga website."""

    def __init__(self, delay: float = 1.0):
        super().__init__('https://www.aloyoga.com', delay)

    def get_product_listing_urls(self) -> List[str]:
        """
        Get all product listing URLs from Aloyoga.

        Returns:
            List of category URLs
        """
        urls = []

        # Main category pages for USA
        categories = [
            '/collections/womens-new-arrivals',
            '/collections/womens-best-sellers',
            '/collections/womens-pants',
            '/collections/womens-leggings',
            '/collections/womens-tops',
            '/collections/womens-bras',
            '/collections/womens-shorts',
            '/collections/womens-dresses',
            '/collections/womens-jackets-and-hoodies',
            '/collections/mens-new-arrivals',
            '/collections/mens-best-sellers',
            '/collections/mens-pants',
            '/collections/mens-tops',
            '/collections/mens-shorts',
        ]

        # Try to get pagination for each category
        for category in categories:
            try:
                url = f"{self.base_url}{category}"
                soup = self.fetch_page(url)
                if not soup:
                    urls.append(url)
                    continue

                # Add first page
                urls.append(url)

                # Check for pagination
                # Aloyoga typically uses ?page=X for pagination
                pagination = soup.find_all('a', href=re.compile(r'\?page=\d+'))
                if pagination:
                    pages = set()
                    for link in pagination:
                        href = link.get('href', '')
                        match = re.search(r'page=(\d+)', href)
                        if match:
                            pages.add(int(match.group(1)))

                    for page_num in sorted(pages):
                        urls.append(f"{url}?page={page_num}")

            except Exception as e:
                print(f"Error getting pagination for {category}: {str(e)}")
                urls.append(f"{self.base_url}{category}")

        return urls

    def extract_products_from_listing(self, soup: BeautifulSoup, page_url: str) -> List[Product]:
        """
        Extract products from Aloyoga listing page.

        Args:
            soup: BeautifulSoup object
            page_url: URL of the listing page

        Returns:
            List of Product objects
        """
        products = []

        # Find product cards - Aloyoga uses various class names
        product_cards = soup.find_all(['div', 'article'], class_=re.compile(r'product|item'))

        # Also look for structured data
        scripts = soup.find_all('script', type='application/ld+json')
        structured_products = []
        for script in scripts:
            try:
                data = json.loads(script.string)
                if isinstance(data, dict) and data.get('@type') == 'Product':
                    structured_products.append(data)
                elif isinstance(data, dict) and data.get('@type') == 'ItemList':
                    if 'itemListElement' in data:
                        for item in data['itemListElement']:
                            if item.get('item', {}).get('@type') == 'Product':
                                structured_products.append(item['item'])
            except:
                continue

        # Process structured data
        for data in structured_products:
            product = Product()
            product.name = data.get('name', '')
            product.url = data.get('url', '')
            if not product.url.startswith('http'):
                product.url = self.base_url + product.url

            offers = data.get('offers', {})
            if isinstance(offers, dict):
                product.price = offers.get('price', '')
                product.in_stock = offers.get('availability', '').endswith('InStock')

            product.image_url = data.get('image', '')
            if isinstance(product.image_url, list):
                product.images = product.image_url
                product.image_url = product.image_url[0] if product.image_url else ''

            product.description = data.get('description', '')
            product.sku = data.get('sku', '')

            rating_data = data.get('aggregateRating', {})
            if rating_data:
                product.rating = rating_data.get('ratingValue')
                product.review_count = rating_data.get('reviewCount')

            if product.name and product.url:
                products.append(product)

        # If no structured data, parse HTML
        if not products:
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
                    name_elem = card.find(['h3', 'h2', 'a'], class_=re.compile(r'title|name'))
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

                    if product.name and product.url:
                        products.append(product)
                except Exception as e:
                    print(f"    Error parsing product card: {str(e)}")
                    continue

        return products

    def extract_product_details(self, product: Product) -> Product:
        """
        Extract detailed information from Aloyoga product page.

        Args:
            product: Product with basic info

        Returns:
            Product with detailed info
        """
        try:
            soup = self.fetch_page(product.url)
            if not soup:
                return product

            # Try to find JSON-LD structured data first
            scripts = soup.find_all('script', type='application/ld+json')
            for script in scripts:
                try:
                    data = json.loads(script.string)
                    if isinstance(data, dict) and data.get('@type') == 'Product':
                        # Update product with detailed info
                        product.description = data.get('description', product.description)
                        product.sku = data.get('sku', product.sku)

                        if 'image' in data:
                            images = data['image']
                            if isinstance(images, list):
                                product.images = images
                            elif isinstance(images, str):
                                product.images = [images]

                        offers = data.get('offers', {})
                        if isinstance(offers, dict):
                            product.price = str(offers.get('price', product.price))
                            product.in_stock = offers.get('availability', '').endswith('InStock')

                        rating_data = data.get('aggregateRating', {})
                        if rating_data:
                            product.rating = rating_data.get('ratingValue')
                            product.review_count = rating_data.get('reviewCount')

                        return product
                except:
                    continue

            # Fallback to HTML parsing
            # Find description
            desc = soup.find(['div', 'p'], class_=re.compile(r'description|details'))
            if desc:
                product.description = desc.get_text(strip=True)

            # Find all images
            images = soup.find_all('img', src=re.compile(r'product|image'))
            product.images = [img.get('src', '') or img.get('data-src', '')
                            for img in images if img.get('src') or img.get('data-src')]

            # Find sizes
            size_select = soup.find(['select', 'div'], {'data-option-name': 'Size'})
            if not size_select:
                size_select = soup.find(class_=re.compile(r'size'))

            if size_select:
                size_options = size_select.find_all(['option', 'button', 'div'])
                product.sizes = [s.get_text(strip=True) for s in size_options if s.get_text(strip=True)]

            # Find colors
            color_select = soup.find(['select', 'div'], {'data-option-name': 'Color'})
            if not color_select:
                color_select = soup.find(class_=re.compile(r'color'))

            if color_select:
                color_options = color_select.find_all(['option', 'button', 'div'])
                product.colors = [c.get_text(strip=True) for c in color_options if c.get_text(strip=True)]

        except Exception as e:
            print(f"      Error extracting product details: {str(e)}")

        return product
