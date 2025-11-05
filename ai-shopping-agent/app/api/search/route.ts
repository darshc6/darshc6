import { NextRequest, NextResponse } from 'next/server';
import { searchAllMarketplaces } from '@/lib/aggregator';

export async function GET(request: NextRequest) {
  try {
    const searchParams = request.nextUrl.searchParams;
    const query = searchParams.get('q');

    if (!query) {
      return NextResponse.json(
        { error: 'Query parameter is required' },
        { status: 400 }
      );
    }

    const products = await searchAllMarketplaces(query);

    return NextResponse.json({
      products,
      query,
      totalResults: products.length,
    });
  } catch (error) {
    console.error('Search API error:', error);
    return NextResponse.json(
      { error: 'Failed to search marketplaces' },
      { status: 500 }
    );
  }
}
