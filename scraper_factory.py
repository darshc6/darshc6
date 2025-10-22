"""
Factory for creating appropriate scrapers based on URL.
"""

from typing import Optional
from urllib.parse import urlparse
from scraper_base import BaseScraper
from aloyoga_scraper import AloyogaScraper
from lululemon_scraper import LululemonScraper


class ScraperFactory:
    """Factory class to create appropriate scraper based on URL."""

    # Map of domains to scraper classes
    SCRAPERS = {
        'aloyoga.com': AloyogaScraper,
        'www.aloyoga.com': AloyogaScraper,
        'lululemon.com': LululemonScraper,
        'shop.lululemon.com': LululemonScraper,
    }

    @classmethod
    def create_scraper(cls, url: str, delay: float = 1.0) -> Optional[BaseScraper]:
        """
        Create appropriate scraper for the given URL.

        Args:
            url: Website URL
            delay: Delay between requests

        Returns:
            Scraper instance or None if not supported
        """
        parsed = urlparse(url)
        domain = parsed.netloc.lower()

        # Remove 'www.' prefix if present for matching
        domain_without_www = domain.replace('www.', '')

        # Try exact match first
        if domain in cls.SCRAPERS:
            scraper_class = cls.SCRAPERS[domain]
            return scraper_class(delay=delay)

        # Try without www
        if domain_without_www in cls.SCRAPERS:
            scraper_class = cls.SCRAPERS[domain_without_www]
            return scraper_class(delay=delay)

        # Try matching any key
        for supported_domain, scraper_class in cls.SCRAPERS.items():
            if supported_domain in domain or domain in supported_domain:
                return scraper_class(delay=delay)

        return None

    @classmethod
    def get_supported_sites(cls) -> list:
        """
        Get list of supported site domains.

        Returns:
            List of supported domains
        """
        unique_sites = set()
        for domain in cls.SCRAPERS.keys():
            # Clean domain name
            clean_domain = domain.replace('www.', '').replace('shop.', '')
            unique_sites.add(clean_domain)

        return sorted(list(unique_sites))

    @classmethod
    def is_supported(cls, url: str) -> bool:
        """
        Check if URL is supported.

        Args:
            url: Website URL

        Returns:
            True if supported
        """
        return cls.create_scraper(url) is not None
