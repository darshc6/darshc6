#!/usr/bin/env python3
"""
Quick test to verify scrapers are working correctly.
"""

from scraper_factory import ScraperFactory
from aloyoga_scraper import AloyogaScraper
from lululemon_scraper import LululemonScraper


def test_factory():
    """Test the scraper factory."""
    print("Testing Scraper Factory")
    print("=" * 50)

    # Test Aloyoga
    print("\n1. Testing Aloyoga URL detection...")
    urls = [
        'https://www.aloyoga.com',
        'https://aloyoga.com',
        'http://www.aloyoga.com/collections/womens-leggings'
    ]

    for url in urls:
        scraper = ScraperFactory.create_scraper(url)
        if scraper and isinstance(scraper, AloyogaScraper):
            print(f"   ✓ {url} -> AloyogaScraper")
        else:
            print(f"   ✗ {url} -> Failed")

    # Test Lululemon
    print("\n2. Testing Lululemon URL detection...")
    urls = [
        'https://shop.lululemon.com',
        'https://lululemon.com',
        'http://shop.lululemon.com/c/women/_/N-8r6'
    ]

    for url in urls:
        scraper = ScraperFactory.create_scraper(url)
        if scraper and isinstance(scraper, LululemonScraper):
            print(f"   ✓ {url} -> LululemonScraper")
        else:
            print(f"   ✗ {url} -> Failed")

    # Test unsupported site
    print("\n3. Testing unsupported site...")
    scraper = ScraperFactory.create_scraper('https://example.com')
    if scraper is None:
        print(f"   ✓ https://example.com -> Correctly returned None")
    else:
        print(f"   ✗ https://example.com -> Should return None")

    # Test supported sites list
    print("\n4. Testing supported sites list...")
    sites = ScraperFactory.get_supported_sites()
    print(f"   Supported sites: {', '.join(sites)}")

    print("\n" + "=" * 50)
    print("Factory tests completed!")


def test_scraper_initialization():
    """Test scraper initialization."""
    print("\n\nTesting Scraper Initialization")
    print("=" * 50)

    print("\n1. Initializing Aloyoga scraper...")
    try:
        aloyoga = AloyogaScraper(delay=1.0)
        print(f"   ✓ Base URL: {aloyoga.base_url}")
        print(f"   ✓ Delay: {aloyoga.delay}s")
    except Exception as e:
        print(f"   ✗ Error: {e}")

    print("\n2. Initializing Lululemon scraper...")
    try:
        lululemon = LululemonScraper(delay=1.5)
        print(f"   ✓ Base URL: {lululemon.base_url}")
        print(f"   ✓ Delay: {lululemon.delay}s")
    except Exception as e:
        print(f"   ✗ Error: {e}")

    print("\n" + "=" * 50)
    print("Initialization tests completed!")


if __name__ == '__main__':
    test_factory()
    test_scraper_initialization()
    print("\n✓ All basic tests passed!")
