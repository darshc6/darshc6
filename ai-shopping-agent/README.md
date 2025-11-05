# 🛍️ AI Shopping Agent

An AI-powered shopping aggregator that searches across multiple marketplaces (eBay, Amazon, Etsy, Poshmark, and more) and displays results in a beautiful Pinterest-like grid. Features an integrated AI chat assistant to help you find cheaper alternatives, different colors, or similar products.

![AI Shopping Agent](https://img.shields.io/badge/AI-Powered-purple) ![Next.js](https://img.shields.io/badge/Next.js-14-black) ![TypeScript](https://img.shields.io/badge/TypeScript-5-blue) ![Tailwind CSS](https://img.shields.io/badge/Tailwind-3-cyan)

## ✨ Features

- 🔍 **Multi-Marketplace Search** - Search across eBay, Amazon, Etsy, Poshmark simultaneously
- 🎨 **Pinterest-Style Grid** - Beautiful, responsive product grid with hover effects
- 🤖 **AI Chat Assistant** - Ask for cheaper alternatives, different colors, or brand suggestions
- 💬 **Smart Product Refinement** - AI understands context and finds exactly what you need
- ⚡ **Fast & Easy to Run** - Simple setup with minimal configuration
- 🎯 **Detailed Product View** - Expandable modal with ratings, shipping info, and more
- 🌟 **Modern UI** - Beautiful gradients, animations, and smooth transitions

## 🚀 Quick Start

### Prerequisites

- Node.js 18+ installed
- An Anthropic API key (get one at [console.anthropic.com](https://console.anthropic.com))

### Installation

1. **Clone or navigate to the project directory:**
```bash
cd ai-shopping-agent
```

2. **Install dependencies:**
```bash
npm install
```

3. **Set up environment variables:**
```bash
cp .env.example .env
```

Then edit `.env` and add your Anthropic API key:
```env
ANTHROPIC_API_KEY=your_actual_api_key_here
```

4. **Run the development server:**
```bash
npm run dev
```

5. **Open your browser:**
Navigate to [http://localhost:3000](http://localhost:3000)

That's it! 🎉

## 🎯 How to Use

1. **Search for Products:**
   - Enter any product name in the search bar (e.g., "wireless headphones", "vintage camera")
   - Click "Search" or press Enter
   - Results from multiple marketplaces will appear in a grid

2. **View Product Details:**
   - Click on any product card
   - See detailed information including ratings, shipping, condition, and location
   - Click "View on [Marketplace]" to visit the actual listing

3. **Chat with AI Assistant:**
   - In the product detail modal, use the AI chat interface
   - Try queries like:
     - "Find me a cheaper alternative"
     - "Show me this in red"
     - "I want Nike instead of Adidas"
     - "Find similar items under $50"
   - The AI will search and update results based on your request

## 🛠️ Tech Stack

- **Framework:** Next.js 14 (App Router)
- **Language:** TypeScript
- **Styling:** Tailwind CSS
- **AI:** Anthropic Claude API
- **Icons:** Lucide React
- **Animations:** Framer Motion & CSS animations
- **Image Optimization:** Next.js Image component

## 📁 Project Structure

```
ai-shopping-agent/
├── app/
│   ├── api/
│   │   ├── search/route.ts      # Product search API
│   │   └── chat/route.ts        # AI chat API
│   ├── layout.tsx               # Root layout
│   ├── page.tsx                 # Main page
│   └── globals.css              # Global styles
├── components/
│   ├── ProductCard.tsx          # Individual product card
│   ├── ProductGrid.tsx          # Pinterest-like grid
│   └── ProductModal.tsx         # Expandable product view with chat
├── lib/
│   ├── aggregator.ts            # Marketplace aggregation logic
│   └── marketplaces/
│       ├── ebay.ts              # eBay search
│       ├── amazon.ts            # Amazon search
│       ├── etsy.ts              # Etsy search
│       └── poshmark.ts          # Poshmark search
├── types/
│   └── index.ts                 # TypeScript types
└── package.json
```

## 🔧 Configuration

### Adding Real Marketplace APIs

The current version uses mock data for demonstration. To connect to real marketplaces:

1. **eBay:** Get an API key from [developer.ebay.com](https://developer.ebay.com)
2. **Etsy:** Get an API key from [www.etsy.com/developers](https://www.etsy.com/developers)
3. **Amazon:** Use Amazon Product Advertising API

Add your API keys to `.env`:
```env
EBAY_APP_ID=your_ebay_app_id
ETSY_API_KEY=your_etsy_api_key
```

Then update the respective files in `lib/marketplaces/` to use the real APIs.

## 🎨 Customization

### Changing Colors

Edit `tailwind.config.ts` to customize the color scheme:

```typescript
theme: {
  extend: {
    colors: {
      primary: '#your-color',
      secondary: '#your-color',
    },
  },
}
```

### Adding More Marketplaces

1. Create a new file in `lib/marketplaces/` (e.g., `walmart.ts`)
2. Implement the search function
3. Add it to `lib/aggregator.ts`

## 📝 Available Scripts

- `npm run dev` - Start development server
- `npm run build` - Build for production
- `npm start` - Start production server
- `npm run lint` - Run ESLint

## 🤝 Contributing

Contributions are welcome! Feel free to:
- Add more marketplace integrations
- Improve the AI chat functionality
- Enhance the UI/UX
- Fix bugs or add features

## 📄 License

MIT License - feel free to use this project however you'd like!

## 🙏 Credits

Built with:
- [Next.js](https://nextjs.org/)
- [Anthropic Claude](https://www.anthropic.com/)
- [Tailwind CSS](https://tailwindcss.com/)
- [Lucide Icons](https://lucide.dev/)

## 💡 Tips

- Use specific search terms for better results
- Try the AI chat to refine your search without starting over
- Click on product cards to see detailed information
- The AI understands context from your previous messages

---

**Happy Shopping! 🛍️**

If you encounter any issues, please check:
1. Node.js version (should be 18+)
2. `.env` file has your Anthropic API key
3. All dependencies are installed (`npm install`)
4. Port 3000 is not in use

For questions or issues, please open an issue on GitHub.
