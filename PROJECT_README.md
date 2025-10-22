# Retail Product Scraper

A robust, extensible web scraping tool for extracting product information from retail websites. Currently supports Aloyoga and Lululemon, with an architecture designed for easy expansion to other sites.

## Features

- **Multi-Site Support**: Specialized scrapers for Aloyoga and Lululemon
- **Comprehensive Data Extraction**:
  - Product names, URLs, and SKUs
  - Prices (regular and sale prices)
  - Images (primary and all available images)
  - Product descriptions
  - Available sizes and colors
  - Stock status
  - Ratings and reviews
  - Category information

- **Robust & Reliable**:
  - Automatic retry logic with exponential backoff
  - Random user-agent rotation
  - Configurable request delays to avoid rate limiting
  - Error handling at every level
  - Session management for efficient scraping

- **Multiple Output Formats**:
  - JSON (with pretty printing)
  - CSV
  - Excel (XLSX)
  - Beautiful terminal output with Rich library

- **Easy to Extend**: Add new retail sites by creating a new scraper class

## Installation

### Prerequisites

- Python 3.8 or higher
- Google Chrome (for Selenium-based scraping)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd darshc6
```

2. Install dependencies:
```bash
pip install -r requirements.txt
```

That's it! The tool will automatically download and manage Chrome WebDriver when needed.

## Usage

### Basic Usage

Scrape all products from Aloyoga:
```bash
python main.py https://www.aloyoga.com
```

Scrape Lululemon products:
```bash
python main.py https://shop.lululemon.com
```

### Advanced Options

**Specify output format and filename:**
```bash
python main.py https://www.aloyoga.com --output aloyoga_products.json --format json
```

**Export to CSV:**
```bash
python main.py https://www.aloyoga.com --format csv --output products.csv
```

**Export to Excel:**
```bash
python main.py https://www.aloyoga.com --format excel --output products.xlsx
```

**Save in all formats at once:**
```bash
python main.py https://www.aloyoga.com --format all --output products
```

**Adjust delay between requests (be respectful to servers):**
```bash
python main.py https://www.aloyoga.com --delay 2.0
```

**Skip individual product detail pages (faster, less detailed):**
```bash
python main.py https://www.aloyoga.com --no-details
```

**List all supported sites:**
```bash
python main.py --list-sites
```

### Command-Line Options

```
usage: main.py [-h] [-o OUTPUT] [-f {json,csv,excel,all}] [-d DELAY]
               [--no-details] [--max-display MAX_DISPLAY] [--list-sites]
               url

positional arguments:
  url                   URL of the retail website to scrape

optional arguments:
  -h, --help            show this help message and exit
  -o OUTPUT, --output OUTPUT
                        Output filename (default: products)
  -f {json,csv,excel,all}, --format {json,csv,excel,all}
                        Output format (default: json)
  -d DELAY, --delay DELAY
                        Delay between requests in seconds (default: 1.0)
  --no-details          Skip fetching individual product details (faster)
  --max-display MAX_DISPLAY
                        Maximum products to display in summary (default: 20)
  --list-sites          List all supported sites and exit
```

## Output Format

### JSON Output

```json
{
  "scrape_date": "2025-10-22T10:30:00",
  "total_products": 150,
  "products": [
    {
      "name": "High-Waist Airbrush Legging",
      "url": "https://www.aloyoga.com/products/...",
      "price": "118.00",
      "sale_price": "88.00",
      "image_url": "https://...",
      "all_images": ["https://...", "https://..."],
      "description": "Our signature Airbrush fabric...",
      "sizes": ["XS", "S", "M", "L", "XL"],
      "colors": ["Black", "Navy", "Sage"],
      "category": "Leggings",
      "sku": "W5491R",
      "in_stock": true,
      "rating": 4.8,
      "review_count": 1245
    }
  ]
}
```

### CSV Output

The CSV includes all fields, with arrays (images, sizes, colors) separated by pipe characters (`|`).

## Architecture

### Project Structure

```
darshc6/
├── main.py                 # CLI entry point
├── scraper_base.py         # Base scraper class and Product model
├── scraper_factory.py      # Factory for creating site-specific scrapers
├── aloyoga_scraper.py      # Aloyoga-specific scraper
├── lululemon_scraper.py    # Lululemon-specific scraper
├── selenium_scraper.py     # Selenium utilities for JS-heavy sites
├── output_formatter.py     # Output formatting utilities
└── requirements.txt        # Python dependencies
```

### Key Components

1. **BaseScraper**: Abstract base class providing:
   - Request handling with retry logic
   - Session management
   - User-agent rotation
   - Common scraping workflows

2. **Site-Specific Scrapers**: Implement three key methods:
   - `get_product_listing_urls()`: Get all category/listing page URLs
   - `extract_products_from_listing()`: Extract products from listing pages
   - `extract_product_details()`: Get detailed info from product pages

3. **ScraperFactory**: Automatically selects the correct scraper based on URL

4. **OutputFormatter**: Handles JSON, CSV, and Excel exports with beautiful terminal output

## Adding Support for New Sites

To add a new retail site:

1. Create a new scraper file (e.g., `newsite_scraper.py`):

```python
from scraper_base import BaseScraper, Product

class NewSiteScraper(BaseScraper):
    def __init__(self, delay: float = 1.0):
        super().__init__('https://www.newsite.com', delay)

    def get_product_listing_urls(self) -> List[str]:
        # Return list of category/listing URLs
        pass

    def extract_products_from_listing(self, soup, page_url) -> List[Product]:
        # Extract products from listing page
        pass

    def extract_product_details(self, product) -> Product:
        # Get detailed product information
        pass
```

2. Register in `scraper_factory.py`:

```python
from newsite_scraper import NewSiteScraper

class ScraperFactory:
    SCRAPERS = {
        'newsite.com': NewSiteScraper,
        # ... existing scrapers
    }
```

That's it! The new site is now supported.

## Best Practices

### Be Respectful

- Use appropriate delays (`--delay` option) to avoid overwhelming servers
- Consider scraping during off-peak hours
- Review the site's `robots.txt` and Terms of Service
- Cache results to avoid redundant requests

### Performance Tips

- Use `--no-details` flag for faster scraping when you don't need product page details
- Increase `--delay` if you encounter rate limiting (HTTP 429 errors)
- For large scrapes, save to JSON periodically to avoid data loss

### Troubleshooting

**No products found:**
- The site structure may have changed
- Try with `--delay 2.0` or higher
- Check if the site requires JavaScript (may need Selenium scraper)

**Rate limiting errors:**
- Increase delay: `--delay 3.0`
- The site may have anti-scraping measures

**ImportError for openpyxl:**
- Excel export is optional: `pip install openpyxl`

## Legal and Ethical Considerations

This tool is provided for educational and personal use only. When using this scraper:

- Respect copyright and intellectual property rights
- Follow the website's Terms of Service
- Don't use scraped data for commercial purposes without permission
- Be mindful of server load
- Consider using official APIs when available

## Dependencies

- `requests`: HTTP library for making requests
- `beautifulsoup4`: HTML parsing
- `lxml`: Fast HTML/XML parser
- `selenium`: Browser automation for JavaScript-heavy sites
- `webdriver-manager`: Automatic WebDriver management
- `pandas`: Data manipulation
- `fake-useragent`: Random user-agent generation
- `tenacity`: Retry logic
- `rich`: Beautiful terminal output
- `openpyxl`: Excel file support

## Contributing

Contributions are welcome! To add support for a new retail site:

1. Create a new scraper following the pattern in existing scrapers
2. Add the scraper to `ScraperFactory`
3. Test thoroughly
4. Submit a pull request

## License

MIT License - See LICENSE file for details

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

## Roadmap

- [ ] Add support for more retail sites (Nike, Adidas, Athleta, etc.)
- [ ] Implement parallel scraping for faster performance
- [ ] Add image downloading capability
- [ ] Create a simple web UI
- [ ] Add database storage option
- [ ] Implement change detection and monitoring
- [ ] Add proxy support for large-scale scraping
