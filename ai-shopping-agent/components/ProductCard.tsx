'use client';

import { Product } from '@/types';
import Image from 'next/image';
import { Star, MapPin } from 'lucide-react';

interface ProductCardProps {
  product: Product;
  onClick: () => void;
}

export default function ProductCard({ product, onClick }: ProductCardProps) {
  return (
    <div
      onClick={onClick}
      className="bg-white rounded-lg shadow-md overflow-hidden cursor-pointer transition-all duration-300 hover:shadow-xl hover:scale-105 group"
    >
      <div className="relative aspect-square overflow-hidden bg-gray-100">
        <Image
          src={product.image}
          alt={product.title}
          fill
          className="object-cover group-hover:scale-110 transition-transform duration-300"
          sizes="(max-width: 768px) 100vw, (max-width: 1200px) 50vw, 33vw"
        />
        <div className="absolute top-2 right-2 bg-white px-2 py-1 rounded-full text-xs font-semibold shadow-md">
          {product.marketplace}
        </div>
      </div>

      <div className="p-4">
        <h3 className="font-semibold text-gray-900 line-clamp-2 mb-2 min-h-[48px]">
          {product.title}
        </h3>

        <div className="flex items-center justify-between mb-2">
          <div className="text-2xl font-bold text-blue-600">
            ${product.price.toFixed(2)}
          </div>
          {product.rating && (
            <div className="flex items-center gap-1 text-sm">
              <Star className="w-4 h-4 fill-yellow-400 text-yellow-400" />
              <span className="font-medium">{product.rating.toFixed(1)}</span>
            </div>
          )}
        </div>

        <div className="space-y-1 text-sm text-gray-600">
          {product.storeName && (
            <div className="flex items-center gap-1">
              <span className="font-medium">{product.storeName}</span>
              {product.storeRating && (
                <span className="text-xs">({product.storeRating.toFixed(1)} ⭐)</span>
              )}
            </div>
          )}

          {product.condition && (
            <div className="text-xs text-gray-500">
              {product.condition}
            </div>
          )}

          {product.shipping && (
            <div className="text-xs text-green-600 font-medium">
              {product.shipping}
            </div>
          )}

          {product.location && (
            <div className="flex items-center gap-1 text-xs text-gray-500">
              <MapPin className="w-3 h-3" />
              {product.location}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
