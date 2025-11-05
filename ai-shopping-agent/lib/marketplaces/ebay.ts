import axios from 'axios';
import { Product } from '@/types';

export async function searchEbay(query: string): Promise<Product[]> {
  try {
    // Using eBay's public RSS feed (no API key required for basic search)
    const response = await axios.get(
      `https://www.ebay.com/sch/i.html?_nkw=${encodeURIComponent(query)}&_sop=12&LH_TitleDesc=1&_rss=1`,
      {
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
        timeout: 10000,
      }
    );

    // For demo purposes, return mock data
    // In production, you'd parse the RSS or use eBay's official API
    return generateMockEbayProducts(query);
  } catch (error) {
    console.error('eBay search error:', error);
    return generateMockEbayProducts(query);
  }
}

function generateMockEbayProducts(query: string): Product[] {
  const products: Product[] = [];
  const count = 5;

  for (let i = 0; i < count; i++) {
    products.push({
      id: `ebay-${Date.now()}-${i}`,
      title: `${query} - Premium Quality ${i + 1}`,
      price: Math.floor(Math.random() * 200) + 20,
      currency: 'USD',
      image: `https://picsum.photos/seed/ebay${i}${query}/400/400`,
      url: `https://www.ebay.com/itm/${Math.random().toString(36).substring(7)}`,
      marketplace: 'eBay',
      rating: 4 + Math.random(),
      storeRating: 4 + Math.random(),
      storeName: `Seller${i + 1}'s Store`,
      condition: ['New', 'Used - Like New', 'Used - Good'][Math.floor(Math.random() * 3)],
      shipping: Math.random() > 0.5 ? 'Free Shipping' : `$${Math.floor(Math.random() * 10) + 5} Shipping`,
      description: `High-quality ${query} available. ${['Top rated seller', 'Fast shipping', 'Great reviews'][Math.floor(Math.random() * 3)]}.`,
      location: ['California, USA', 'New York, USA', 'Texas, USA'][Math.floor(Math.random() * 3)],
    });
  }

  return products;
}
