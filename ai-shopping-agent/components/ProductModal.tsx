'use client';

import { Product, ChatMessage } from '@/types';
import { useState, useRef, useEffect } from 'react';
import Image from 'next/image';
import { X, Star, MapPin, ExternalLink, Send, Bot } from 'lucide-react';

interface ProductModalProps {
  product: Product | null;
  isOpen: boolean;
  onClose: () => void;
  onNewSearch: (products: Product[]) => void;
}

export default function ProductModal({ product, isOpen, onClose, onNewSearch }: ProductModalProps) {
  const [chatMessages, setChatMessages] = useState<ChatMessage[]>([]);
  const [inputMessage, setInputMessage] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const chatEndRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (isOpen && product) {
      // Reset chat when opening a new product
      setChatMessages([
        {
          role: 'assistant',
          content: `Hi! I'm here to help you find the perfect product. You can ask me to find cheaper alternatives, different colors, other brands, or anything else!`,
        },
      ]);
    }
  }, [isOpen, product]);

  useEffect(() => {
    chatEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [chatMessages]);

  if (!isOpen || !product) return null;

  const handleSendMessage = async () => {
    if (!inputMessage.trim() || isLoading) return;

    const userMessage = inputMessage.trim();
    setInputMessage('');

    // Add user message to chat
    const newMessages: ChatMessage[] = [
      ...chatMessages,
      { role: 'user', content: userMessage },
    ];
    setChatMessages(newMessages);
    setIsLoading(true);

    try {
      const response = await fetch('/api/chat', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          message: userMessage,
          currentProduct: product,
          conversationHistory: newMessages,
        }),
      });

      const data = await response.json();

      // Add assistant response
      setChatMessages([
        ...newMessages,
        { role: 'assistant', content: data.message },
      ]);

      // Update the main product grid with new results
      if (data.products && data.products.length > 0) {
        onNewSearch(data.products);
      }
    } catch (error) {
      console.error('Error sending message:', error);
      setChatMessages([
        ...newMessages,
        { role: 'assistant', content: 'Sorry, I encountered an error. Please try again.' },
      ]);
    } finally {
      setIsLoading(false);
    }
  };

  const handleKeyPress = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      handleSendMessage();
    }
  };

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 z-50 flex items-center justify-center p-4 animate-fade-in">
      <div className="bg-white rounded-2xl shadow-2xl max-w-6xl w-full max-h-[90vh] overflow-hidden animate-slide-up">
        <div className="flex flex-col h-full max-h-[90vh]">
          {/* Header */}
          <div className="flex items-center justify-between p-6 border-b">
            <h2 className="text-2xl font-bold text-gray-900">Product Details</h2>
            <button
              onClick={onClose}
              className="p-2 hover:bg-gray-100 rounded-full transition-colors"
            >
              <X className="w-6 h-6" />
            </button>
          </div>

          {/* Content */}
          <div className="flex-1 overflow-y-auto">
            <div className="grid md:grid-cols-2 gap-8 p-6">
              {/* Left: Product Details */}
              <div>
                <div className="relative aspect-square rounded-lg overflow-hidden bg-gray-100 mb-4">
                  <Image
                    src={product.image}
                    alt={product.title}
                    fill
                    className="object-cover"
                    sizes="(max-width: 768px) 100vw, 50vw"
                  />
                </div>

                <div className="space-y-4">
                  <div>
                    <span className="inline-block bg-blue-100 text-blue-800 text-sm font-semibold px-3 py-1 rounded-full mb-2">
                      {product.marketplace}
                    </span>
                    <h3 className="text-2xl font-bold text-gray-900 mb-2">
                      {product.title}
                    </h3>
                    <div className="text-4xl font-bold text-blue-600 mb-4">
                      ${product.price.toFixed(2)}
                    </div>
                  </div>

                  <div className="space-y-2 text-sm">
                    {product.storeName && (
                      <div className="flex items-center justify-between py-2 border-b">
                        <span className="text-gray-600">Store</span>
                        <span className="font-medium">{product.storeName}</span>
                      </div>
                    )}

                    {product.rating && (
                      <div className="flex items-center justify-between py-2 border-b">
                        <span className="text-gray-600">Product Rating</span>
                        <div className="flex items-center gap-1">
                          <Star className="w-4 h-4 fill-yellow-400 text-yellow-400" />
                          <span className="font-medium">{product.rating.toFixed(1)}</span>
                        </div>
                      </div>
                    )}

                    {product.storeRating && (
                      <div className="flex items-center justify-between py-2 border-b">
                        <span className="text-gray-600">Store Rating</span>
                        <div className="flex items-center gap-1">
                          <Star className="w-4 h-4 fill-yellow-400 text-yellow-400" />
                          <span className="font-medium">{product.storeRating.toFixed(1)}</span>
                        </div>
                      </div>
                    )}

                    {product.condition && (
                      <div className="flex items-center justify-between py-2 border-b">
                        <span className="text-gray-600">Condition</span>
                        <span className="font-medium">{product.condition}</span>
                      </div>
                    )}

                    {product.shipping && (
                      <div className="flex items-center justify-between py-2 border-b">
                        <span className="text-gray-600">Shipping</span>
                        <span className="font-medium text-green-600">{product.shipping}</span>
                      </div>
                    )}

                    {product.location && (
                      <div className="flex items-center justify-between py-2 border-b">
                        <span className="text-gray-600">Location</span>
                        <div className="flex items-center gap-1">
                          <MapPin className="w-4 h-4" />
                          <span className="font-medium">{product.location}</span>
                        </div>
                      </div>
                    )}
                  </div>

                  {product.description && (
                    <div className="mt-4">
                      <h4 className="font-semibold text-gray-900 mb-2">Description</h4>
                      <p className="text-gray-600">{product.description}</p>
                    </div>
                  )}

                  <a
                    href={product.url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="flex items-center justify-center gap-2 w-full bg-blue-600 text-white py-3 rounded-lg hover:bg-blue-700 transition-colors font-semibold mt-6"
                  >
                    View on {product.marketplace}
                    <ExternalLink className="w-5 h-5" />
                  </a>
                </div>
              </div>

              {/* Right: AI Chat */}
              <div className="flex flex-col h-full">
                <div className="bg-gradient-to-r from-purple-600 to-blue-600 text-white p-4 rounded-lg mb-4">
                  <div className="flex items-center gap-2 mb-2">
                    <Bot className="w-6 h-6" />
                    <h4 className="font-semibold text-lg">AI Shopping Assistant</h4>
                  </div>
                  <p className="text-sm opacity-90">
                    Ask me to find cheaper alternatives, different colors, other brands, or similar items!
                  </p>
                </div>

                {/* Chat Messages */}
                <div className="flex-1 overflow-y-auto bg-gray-50 rounded-lg p-4 mb-4 min-h-[300px] max-h-[400px]">
                  {chatMessages.map((msg, index) => (
                    <div
                      key={index}
                      className={`mb-4 ${msg.role === 'user' ? 'text-right' : 'text-left'}`}
                    >
                      <div
                        className={`inline-block max-w-[80%] p-3 rounded-lg ${
                          msg.role === 'user'
                            ? 'bg-blue-600 text-white'
                            : 'bg-white text-gray-900 shadow-sm'
                        }`}
                      >
                        {msg.content}
                      </div>
                    </div>
                  ))}
                  {isLoading && (
                    <div className="text-left mb-4">
                      <div className="inline-block bg-white text-gray-900 shadow-sm p-3 rounded-lg">
                        <div className="loading-dots">
                          <span></span>
                          <span></span>
                          <span></span>
                        </div>
                      </div>
                    </div>
                  )}
                  <div ref={chatEndRef} />
                </div>

                {/* Chat Input */}
                <div className="flex gap-2">
                  <input
                    type="text"
                    value={inputMessage}
                    onChange={(e) => setInputMessage(e.target.value)}
                    onKeyPress={handleKeyPress}
                    placeholder="Ask for cheaper, different color, other brand..."
                    className="flex-1 px-4 py-3 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
                    disabled={isLoading}
                  />
                  <button
                    onClick={handleSendMessage}
                    disabled={isLoading || !inputMessage.trim()}
                    className="bg-blue-600 text-white px-6 py-3 rounded-lg hover:bg-blue-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed flex items-center gap-2 font-semibold"
                  >
                    <Send className="w-5 h-5" />
                    Send
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
