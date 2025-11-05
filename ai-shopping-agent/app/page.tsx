'use client';

import { useState } from 'react';
import { Product } from '@/types';
import ProductGrid from '@/components/ProductGrid';
import ProductModal from '@/components/ProductModal';
import { Search, ShoppingBag, Sparkles } from 'lucide-react';

export default function Home() {
  const [searchQuery, setSearchQuery] = useState('');
  const [products, setProducts] = useState<Product[]>([]);
  const [isLoading, setIsLoading] = useState(false);
  const [selectedProduct, setSelectedProduct] = useState<Product | null>(null);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [hasSearched, setHasSearched] = useState(false);

  const handleSearch = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!searchQuery.trim() || isLoading) return;

    setIsLoading(true);
    setHasSearched(true);

    try {
      const response = await fetch(`/api/search?q=${encodeURIComponent(searchQuery)}`);
      const data = await response.json();
      setProducts(data.products || []);
    } catch (error) {
      console.error('Search error:', error);
      setProducts([]);
    } finally {
      setIsLoading(false);
    }
  };

  const handleProductClick = (product: Product) => {
    setSelectedProduct(product);
    setIsModalOpen(true);
  };

  const handleCloseModal = () => {
    setIsModalOpen(false);
    setTimeout(() => setSelectedProduct(null), 300);
  };

  const handleNewSearch = (newProducts: Product[]) => {
    setProducts(newProducts);
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 via-white to-purple-50">
      {/* Header */}
      <header className="bg-white shadow-sm sticky top-0 z-40">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="bg-gradient-to-r from-blue-600 to-purple-600 p-2 rounded-lg">
                <ShoppingBag className="w-6 h-6 text-white" />
              </div>
              <h1 className="text-2xl font-bold bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent">
                AI Shopping Agent
              </h1>
            </div>
            <div className="flex items-center gap-2 text-sm text-gray-600">
              <Sparkles className="w-4 h-4 text-purple-600" />
              <span className="hidden sm:inline">Powered by AI</span>
            </div>
          </div>
        </div>
      </header>

      {/* Hero / Search Section */}
      <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div className="text-center mb-8">
          <h2 className="text-4xl sm:text-5xl font-bold text-gray-900 mb-4">
            Find Anything, Anywhere
          </h2>
          <p className="text-lg text-gray-600">
            Search across eBay, Amazon, Etsy, Poshmark, and more in one place
          </p>
        </div>

        {/* Search Bar */}
        <form onSubmit={handleSearch} className="relative">
          <div className="flex gap-2">
            <div className="relative flex-1">
              <Search className="absolute left-4 top-1/2 transform -translate-y-1/2 text-gray-400 w-5 h-5" />
              <input
                type="text"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                placeholder="Search for anything... (e.g., vintage camera, wireless headphones, red dress)"
                className="w-full pl-12 pr-4 py-4 text-lg border-2 border-gray-200 rounded-xl focus:outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-200 transition-all"
              />
            </div>
            <button
              type="submit"
              disabled={isLoading || !searchQuery.trim()}
              className="bg-gradient-to-r from-blue-600 to-purple-600 text-white px-8 py-4 rounded-xl hover:from-blue-700 hover:to-purple-700 transition-all disabled:opacity-50 disabled:cursor-not-allowed font-semibold shadow-lg hover:shadow-xl"
            >
              {isLoading ? (
                <div className="loading-dots">
                  <span className="bg-white"></span>
                  <span className="bg-white"></span>
                  <span className="bg-white"></span>
                </div>
              ) : (
                'Search'
              )}
            </button>
          </div>
        </form>

        {/* Quick Search Examples */}
        {!hasSearched && (
          <div className="mt-6 flex flex-wrap gap-2 justify-center">
            <span className="text-sm text-gray-600">Try:</span>
            {['wireless headphones', 'vintage camera', 'leather jacket', 'yoga mat'].map((example) => (
              <button
                key={example}
                onClick={() => {
                  setSearchQuery(example);
                }}
                className="text-sm bg-white border border-gray-200 px-3 py-1 rounded-full hover:border-blue-500 hover:text-blue-600 transition-colors"
              >
                {example}
              </button>
            ))}
          </div>
        )}
      </div>

      {/* Loading State */}
      {isLoading && (
        <div className="text-center py-12">
          <div className="inline-block animate-spin rounded-full h-12 w-12 border-4 border-gray-200 border-t-blue-600"></div>
          <p className="mt-4 text-gray-600">Searching all marketplaces...</p>
        </div>
      )}

      {/* Results */}
      {!isLoading && hasSearched && (
        <div className="max-w-7xl mx-auto">
          {products.length > 0 && (
            <div className="px-4 sm:px-6 lg:px-8 mb-4">
              <p className="text-gray-600">
                Found <span className="font-semibold text-gray-900">{products.length}</span> results
                for &quot;<span className="font-semibold text-gray-900">{searchQuery}</span>&quot;
              </p>
            </div>
          )}
          <ProductGrid products={products} onProductClick={handleProductClick} />
        </div>
      )}

      {/* Welcome State */}
      {!hasSearched && !isLoading && (
        <div className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
          <div className="grid md:grid-cols-3 gap-6">
            <div className="bg-white p-6 rounded-xl shadow-sm">
              <div className="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center mb-4">
                <Search className="w-6 h-6 text-blue-600" />
              </div>
              <h3 className="font-semibold text-lg mb-2">Multi-Platform Search</h3>
              <p className="text-gray-600 text-sm">
                Search across multiple marketplaces simultaneously and get results in one beautiful view.
              </p>
            </div>

            <div className="bg-white p-6 rounded-xl shadow-sm">
              <div className="w-12 h-12 bg-purple-100 rounded-lg flex items-center justify-center mb-4">
                <Sparkles className="w-6 h-6 text-purple-600" />
              </div>
              <h3 className="font-semibold text-lg mb-2">AI-Powered Chat</h3>
              <p className="text-gray-600 text-sm">
                Chat with AI to find cheaper alternatives, different colors, or similar products instantly.
              </p>
            </div>

            <div className="bg-white p-6 rounded-xl shadow-sm">
              <div className="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center mb-4">
                <ShoppingBag className="w-6 h-6 text-green-600" />
              </div>
              <h3 className="font-semibold text-lg mb-2">Compare Easily</h3>
              <p className="text-gray-600 text-sm">
                View prices, ratings, and details from multiple sellers to make the best purchase decision.
              </p>
            </div>
          </div>
        </div>
      )}

      {/* Product Modal */}
      <ProductModal
        product={selectedProduct}
        isOpen={isModalOpen}
        onClose={handleCloseModal}
        onNewSearch={handleNewSearch}
      />
    </div>
  );
}
