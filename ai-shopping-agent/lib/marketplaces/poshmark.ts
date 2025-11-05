import axios from 'axios';
import { Product } from '@/types';

export async function searchPoshmark(query: string): Promise<Product[]> {
  try {
    // For demo purposes, return mock data
    // In production, scrape or use Poshmark's API if available
    return generateMockPoshmarkProducts(query);
  } catch (error) {
    console.error('Poshmark search error:', error);
    return generateMockPoshmarkProducts(query);
  }
}

function generateMockPoshmarkProducts(query: string): Product[] {
  const products: Product[] = [];
  const count = 5;

  for (let i = 0; i < count; i++) {
    products.push({
      id: `poshmark-${Date.now()}-${i}`,
      title: `${query} - Fashion ${i + 1}`,
      price: Math.floor(Math.random() * 100) + 10,
      currency: 'USD',
      image: `https://picsum.photos/seed/posh${i}${query}/400/400`,
      url: `https://poshmark.com/listing/${Math.random().toString(36).substring(7)}`,
      marketplace: 'Poshmark',
      rating: 4 + Math.random(),
      storeRating: 4 + Math.random(),
      storeName: `@fashionista${i + 1}`,
      condition: ['New with Tags', 'Like New', 'Good'][Math.floor(Math.random() * 3)],
      shipping: 'Posh Protect Shipping',
      description: `Trendy ${query} in great condition. Authentic and ready to ship.`,
      location: ['Los Angeles', 'Miami', 'Chicago'][Math.floor(Math.random() * 3)],
    });
  }

  return products;
}
