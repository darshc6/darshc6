export interface Product {
  id: string;
  title: string;
  price: number;
  currency: string;
  image: string;
  url: string;
  marketplace: string;
  rating?: number;
  storeRating?: number;
  storeName?: string;
  condition?: string;
  shipping?: string;
  description?: string;
  location?: string;
}

export interface SearchResponse {
  products: Product[];
  query: string;
  totalResults: number;
}

export interface ChatMessage {
  role: 'user' | 'assistant';
  content: string;
}

export interface ChatRequest {
  message: string;
  currentProduct: Product;
  conversationHistory: ChatMessage[];
}
