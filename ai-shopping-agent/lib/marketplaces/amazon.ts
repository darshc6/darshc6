import axios from 'axios';
import { Product } from '@/types';

export async function searchAmazon(query: string): Promise<Product[]> {
  try {
    // For demo purposes, return mock data
    // In production, use Amazon Product Advertising API
    return generateMockAmazonProducts(query);
  } catch (error) {
    console.error('Amazon search error:', error);
    return generateMockAmazonProducts(query);
  }
}

function generateMockAmazonProducts(query: string): Product[] {
  const products: Product[] = [];
  const count = 6;

  for (let i = 0; i < count; i++) {
    products.push({
      id: `amazon-${Date.now()}-${i}`,
      title: `${query} - ${['Best Seller', 'Amazon\'s Choice', 'Premium'][Math.floor(Math.random() * 3)]} ${i + 1}`,
      price: Math.floor(Math.random() * 300) + 15,
      currency: 'USD',
      image: `https://picsum.photos/seed/amazon${i}${query}/400/400`,
      url: `https://www.amazon.com/dp/${Math.random().toString(36).substring(7)}`,
      marketplace: 'Amazon',
      rating: 3.5 + Math.random() * 1.5,
      storeRating: 4 + Math.random(),
      storeName: Math.random() > 0.5 ? 'Amazon.com' : `Brand${i + 1} Official`,
      condition: 'New',
      shipping: Math.random() > 0.4 ? 'Prime FREE Delivery' : `$${Math.floor(Math.random() * 12) + 4} Shipping`,
      description: `${query} with fast Prime shipping. High quality and verified reviews.`,
      location: 'Ships from Amazon',
    });
  }

  return products;
}
