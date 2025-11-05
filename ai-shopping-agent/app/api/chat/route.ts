import { NextRequest, NextResponse } from 'next/server';
import Anthropic from '@anthropic-ai/sdk';
import { searchAllMarketplaces } from '@/lib/aggregator';

const anthropic = new Anthropic({
  apiKey: process.env.ANTHROPIC_API_KEY || '',
});

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const { message, currentProduct, conversationHistory } = body;

    if (!message) {
      return NextResponse.json(
        { error: 'Message is required' },
        { status: 400 }
      );
    }

    // Extract search intent from the user's message
    const searchQuery = await extractSearchQuery(message, currentProduct, conversationHistory);

    // Search for products based on the refined query
    const products = await searchAllMarketplaces(searchQuery);

    // Generate a response
    const assistantMessage = `I found ${products.length} items matching "${searchQuery}". Take a look at the results below!`;

    return NextResponse.json({
      message: assistantMessage,
      products,
      searchQuery,
    });
  } catch (error) {
    console.error('Chat API error:', error);
    return NextResponse.json(
      { error: 'Failed to process chat message' },
      { status: 500 }
    );
  }
}

async function extractSearchQuery(
  userMessage: string,
  currentProduct: any,
  conversationHistory: any[]
): Promise<string> {
  try {
    const messages = [
      ...conversationHistory.slice(-4), // Keep last 4 messages for context
      {
        role: 'user' as const,
        content: userMessage,
      },
    ];

    const response = await anthropic.messages.create({
      model: 'claude-3-5-sonnet-20241022',
      max_tokens: 200,
      system: `You are a shopping assistant. The user is looking at a product: "${currentProduct?.title || 'unknown product'}".

Your task is to extract a search query from the user's message. The user might ask for:
- A cheaper alternative
- A different color/size
- A different brand
- Similar items
- Different features

Extract ONLY the search query that should be used to find products. Be concise and specific.

Examples:
User: "I want this but cheaper" -> Extract: "${currentProduct?.title || 'product'} budget affordable"
User: "Show me a red version" -> Extract: "red ${currentProduct?.title || 'product'}"
User: "I want Nike instead" -> Extract: "Nike ${currentProduct?.title || 'product'}"
User: "wireless headphones under $50" -> Extract: "wireless headphones under 50"

Respond with ONLY the search query, nothing else.`,
      messages,
    });

    const searchQuery = response.content[0].type === 'text'
      ? response.content[0].text.trim()
      : currentProduct?.title || 'products';

    return searchQuery;
  } catch (error) {
    console.error('Error extracting search query:', error);
    // Fallback to simple keyword extraction
    return userMessage;
  }
}
