import { Product } from '@/types';
import { searchEbay } from './marketplaces/ebay';
import { searchEtsy } from './marketplaces/etsy';
import { searchAmazon } from './marketplaces/amazon';
import { searchPoshmark } from './marketplaces/poshmark';

export async function searchAllMarketplaces(query: string): Promise<Product[]> {
  console.log(`Searching all marketplaces for: ${query}`);

  try {
    // Search all marketplaces in parallel
    const [ebayProducts, etsyProducts, amazonProducts, poshmarkProducts] = await Promise.allSettled([
      searchEbay(query),
      searchEtsy(query),
      searchAmazon(query),
      searchPoshmark(query),
    ]);

    // Combine all results
    const allProducts: Product[] = [];

    if (ebayProducts.status === 'fulfilled') {
      allProducts.push(...ebayProducts.value);
    }
    if (etsyProducts.status === 'fulfilled') {
      allProducts.push(...etsyProducts.value);
    }
    if (amazonProducts.status === 'fulfilled') {
      allProducts.push(...amazonProducts.value);
    }
    if (poshmarkProducts.status === 'fulfilled') {
      allProducts.push(...poshmarkProducts.value);
    }

    // Shuffle for variety
    return shuffleArray(allProducts);
  } catch (error) {
    console.error('Error searching marketplaces:', error);
    throw error;
  }
}

function shuffleArray<T>(array: T[]): T[] {
  const shuffled = [...array];
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
  }
  return shuffled;
}
