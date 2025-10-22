- 👋 Hi, I'm @darshc6
- 👀 I'm interested in Swift and App Dev
- 🌱 I'm currently learning Swift UI and React Native
- 💞️ I'm looking to collaborate on app ideas
- 📫 How to reach me nxteon@gmail.com

---

## Retail Product Scraper

A robust, extensible web scraping tool for extracting product information from retail websites like Aloyoga and Lululemon.

### Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Or use the setup script
chmod +x setup.sh
./setup.sh

# Scrape a site
python main.py https://www.aloyoga.com --output products.json
```

### Features

- Multi-site support (Aloyoga, Lululemon)
- Comprehensive product data extraction (name, price, images, sizes, colors, stock status)
- Multiple output formats (JSON, CSV, Excel)
- Robust retry logic and error handling
- Beautiful terminal output
- Easy to extend for new sites

### Usage Examples

```bash
# List supported sites
python main.py --list-sites

# Basic scraping
python main.py https://www.aloyoga.com

# Export to CSV
python main.py https://shop.lululemon.com --format csv

# Fast scraping (skip product details)
python main.py https://www.aloyoga.com --no-details

# Save all formats
python main.py https://www.aloyoga.com --format all
```

### Documentation

See [PROJECT_README.md](PROJECT_README.md) for full documentation.

<!---
darshc6/darshc6 is a ✨ special ✨ repository because its `README.md` (this file) appears on your GitHub profile.
You can click the Preview link to take a look at your changes.
--->
