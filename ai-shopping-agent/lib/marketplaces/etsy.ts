import axios from 'axios';
import { Product } from '@/types';

export async function searchEtsy(query: string): Promise<Product[]> {
  try {
    // For demo purposes, return mock data
    // In production, use Etsy's official API with your API key
    return generateMockEtsyProducts(query);
  } catch (error) {
    console.error('Etsy search error:', error);
    return generateMockEtsyProducts(query);
  }
}

function generateMockEtsyProducts(query: string): Product[] {
  const products: Product[] = [];
  const count = 5;

  for (let i = 0; i < count; i++) {
    products.push({
      id: `etsy-${Date.now()}-${i}`,
      title: `Handmade ${query} ${i + 1}`,
      price: Math.floor(Math.random() * 150) + 25,
      currency: 'USD',
      image: `https://picsum.photos/seed/etsy${i}${query}/400/400`,
      url: `https://www.etsy.com/listing/${Math.random().toString(36).substring(7)}`,
      marketplace: 'Etsy',
      rating: 4.5 + Math.random() * 0.5,
      storeRating: 4.5 + Math.random() * 0.5,
      storeName: `Artisan${i + 1}Crafts`,
      condition: 'New',
      shipping: Math.random() > 0.3 ? 'Free Shipping' : `$${Math.floor(Math.random() * 8) + 3} Shipping`,
      description: `Handcrafted ${query} made with love. Unique artisan design.`,
      location: ['Portland, OR', 'Brooklyn, NY', 'Austin, TX'][Math.floor(Math.random() * 3)],
    });
  }

  return products;
}
