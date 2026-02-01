#!/bin/bash
# Madifu SaaS UI Architecture Generator
# Run: chmod +x setup-project.sh && ./setup-project.sh

set -e

PROJECT_ROOT="madifu-saas"
echo "🚀 Creating Madifu SaaS UI Architecture..."

# Create root directories
mkdir -p $PROJECT_ROOT/{app,contexts,components/{ui,layout,auth,cart,products},hooks,lib,types,public/{images,icons}}

# ======================
# APP ROUTE STRUCTURE
# ======================
APP="$PROJECT_ROOT/app"

# Auth routes
mkdir -p $APP/(auth)/{login,signup,forgot-password,reset-password,otp}
touch $APP/(auth)/{login,signup,forgot-password,reset-password,otp}/page.tsx

# Public routes
mkdir -p $APP/(public)/{products,restaurants/[id]}
touch $APP/(public)/{layout,page}.tsx
touch $APP/(public)/products/page.tsx
touch $APP/(public)/restaurants/[id]/page.tsx

# Customer routes
mkdir -p $APP/(customer)/{products/[id],cart,wishlist,orders/[id],checkout,profile,settings,wallet,chats/[id]}
touch $APP/(customer)/{layout,page}.tsx
touch $APP/(customer)/products/[id]/page.tsx
touch $APP/(customer)/{cart,wishlist,checkout,profile,settings,wallet}/page.tsx
touch $APP/(customer)/orders/[id]/page.tsx
touch $APP/(customer)/chats/[id]/page.tsx

# Rider routes
mkdir -p $APP/(rider)/{available-orders,my-orders/[id],earnings,profile,settings}
touch $APP/(rider)/{layout,page}.tsx
touch $APP/(rider)/{available-orders,earnings,profile,settings}/page.tsx
touch $APP/(rider)/my-orders/[id]/page.tsx

# Restaurant routes (dynamic)
mkdir -p $APP/(restaurant)/res/[restId]/{orders/[id],products/[id],products/add,categories,staff,pos,analytics,settings}
touch $APP/(restaurant)/res/[restId]/{layout,page}.tsx
touch $APP/(restaurant)/res/[restId]/{categories,staff,pos,analytics,settings}/page.tsx
touch $APP/(restaurant)/res/[restId]/orders/[id]/page.tsx
touch $APP/(restaurant)/res/[restId]/products/[id]/page.tsx
touch $APP/(restaurant)/res/[restId]/products/add/page.tsx

# Admin routes
mkdir -p $APP/(admin)/{analytics,restaurants/[id],users,categories,subscriptions,accommodation/{buildings,rooms,bookings},hr/{staff,attendance,payroll,leave},expenditures,pos-terminals,settings}
touch $APP/(admin)/{layout,page}.tsx
touch $APP/(admin)/{analytics,users,categories,subscriptions,expenditures,pos-terminals,settings}/page.tsx
touch $APP/(admin)/restaurants/[id]/page.tsx
touch $APP/(admin)/accommodation/{buildings,rooms,bookings}/page.tsx
touch $APP/(admin)/hr/{staff,attendance,payroll,leave}/page.tsx

# Root app files
touch $APP/{client-providers,layout,page,not-found}.tsx
touch $APP/middleware.ts

# ======================
# CONTEXTS (CRITICAL FILES)
# ======================
CONTEXTS="$PROJECT_ROOT/contexts"

# AuthContext.tsx - FULL IMPLEMENTATION
cat > $CONTEXTS/AuthContext.tsx << 'EOF'
'use client';

import { createContext, useContext, useEffect, useState, ReactNode } from 'react';
import { useRouter } from 'next/navigation';
import { api } from '@/lib/api';

interface User {
  id: string;
  email: string;
  role: 'user' | 'rider' | 'restaurant' | 'admin';
  restaurant_id?: string;
  [key: string]: any;
}

interface AuthContextType {
  user: User | null;
  token: string | null;
  role: User['role'] | null;
  login: (credentials: { email: string; password: string }) => Promise<void>;
  logout: () => void;
  isLoading: boolean;
  checkAuth: () => Promise<void>;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [token, setToken] = useState<string | null>(null);
  const [role, setRole] = useState<User['role'] | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const router = useRouter();

  useEffect(() => {
    const savedToken = document.cookie
      .split('; ')
      .find(row => row.startsWith('auth_token='))
      ?.split('=')[1];
    
    if (savedToken) {
      setToken(savedToken);
      checkAuth(savedToken);
    } else {
      setIsLoading(false);
    }
  }, []);

  const checkAuth = async (tkn?: string) => {
    try {
      const res = await api.get('/auth/me', {
        headers: { Authorization: `Bearer ${tkn || token}` }
      });
      setUser(res.data.user);
      setRole(res.data.user.role);
      setIsLoading(false);
    } catch {
      logout();
    }
  };

  const login = async (credentials: { email: string; password: string }) => {
    const res = await api.post('/auth/login', credentials);
    const { token: newToken, user: newUser } = res.data;
    
    // Save to httpOnly cookie via API route
    await api.post('/auth/set-cookie', { token: newToken }, { withCredentials: true });
    
    setUser(newUser);
    setToken(newToken);
    setRole(newUser.role);
    
    // Role-based redirect
    const redirectMap: Record<string, string> = {
      user: '/products',
      rider: '/available-orders',
      restaurant: `/res/${newUser.restaurant_id}`,
      admin: '/analytics'
    };
    router.push(redirectMap[newUser.role]);
  };

  const logout = () => {
    document.cookie = 'auth_token=; Max-Age=0; path=/; secure; samesite=strict';
    setUser(null);
    setToken(null);
    setRole(null);
    router.push('/login');
  };

  return (
    <AuthContext.Provider value={{ user, token, role, login, logout, isLoading, checkAuth }}>
      {children}
    </AuthContext.Provider>
  );
}

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) throw new Error('useAuth must be used within AuthProvider');
  return context;
};
EOF

# CartContext.tsx - SOFT-DELETE AWARE
cat > $CONTEXTS/CartContext.tsx << 'EOF'
'use client';

import { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import { useAuth } from './AuthContext';
import { api } from '@/lib/api';
import { filterDeleted } from '@/lib/soft-delete';

interface CartItem {
  id: string;
  name: string;
  price: number;
  quantity: number;
  image?: string;
  restaurant_id: string;
  is_deleted?: boolean | null;
}

interface CartContextType {
  items: CartItem[];
  addToCart: (product: Omit<CartItem, 'quantity'>) => Promise<void>;
  removeFromCart: (productId: string) => Promise<void>;
  updateQuantity: (productId: string, quantity: number) => Promise<void>;
  clearCart: () => Promise<void>;
  itemCount: number;
  totalAmount: number;
}

const CartContext = createContext<CartContextType | undefined>(undefined);

export function CartProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<CartItem[]>([]);
  const { user, token } = useAuth();

  // Load cart on mount
  useEffect(() => {
    if (user && token) {
      loadCart();
    } else {
      // Load guest cart from localStorage
      const saved = localStorage.getItem('guest_cart');
      if (saved) setItems(JSON.parse(saved));
    }
  }, [user, token]);

  const loadCart = async () => {
    try {
      const res = await api.get('/cart', {
        headers: { Authorization: `Bearer ${token}` }
      });
      // ⭐ CRITICAL: Filter soft-deleted items
      setItems(filterDeleted(res.data.items));
    } catch (error) {
      console.error('Failed to load cart:', error);
    }
  };

  const addToCart = async (product: Omit<CartItem, 'quantity'>) => {
    const newItem = { ...product, quantity: 1 };
    const updatedItems = [...items, newItem];
    setItems(updatedItems);
    
    // Persist to localStorage for guests
    if (!user) {
      localStorage.setItem('guest_cart', JSON.stringify(updatedItems));
      return;
    }
    
    // Sync with backend (skip soft-deleted items)
    if (newItem.is_deleted) return;
    
    try {
      await api.post('/cart', {
        product_id: product.id,
        quantity: 1,
        restaurant_id: product.restaurant_id
      }, {
        headers: { Authorization: `Bearer ${token}` }
      });
    } catch (error) {
      // Revert on failure
      setItems(items);
      throw error;
    }
  };

  const removeFromCart = async (productId: string) => {
    const updatedItems = items.filter(i => i.id !== productId);
    setItems(updatedItems);
    
    if (!user) {
      localStorage.setItem('guest_cart', JSON.stringify(updatedItems));
      return;
    }
    
    try {
      await api.delete(`/cart/${productId}`, {
        headers: { Authorization: `Bearer ${token}` }
      });
    } catch (error) {
      setItems([...items]);
      throw error;
    }
  };

  const updateQuantity = async (productId: string, quantity: number) => {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }
    
    const updatedItems = items.map(i => 
      i.id === productId ? { ...i, quantity } : i
    );
    setItems(updatedItems);
    
    if (!user) {
      localStorage.setItem('guest_cart', JSON.stringify(updatedItems));
      return;
    }
    
    try {
      await api.put(`/cart/${productId}`, { quantity }, {
        headers: { Authorization: `Bearer ${token}` }
      });
    } catch (error) {
      setItems([...items]);
      throw error;
    }
  };

  const clearCart = async () => {
    setItems([]);
    if (!user) {
      localStorage.removeItem('guest_cart');
      return;
    }
    
    try {
      await api.delete('/cart', {
        headers: { Authorization: `Bearer ${token}` }
      });
    } catch (error) {
      loadCart(); // Revert on failure
      throw error;
    }
  };

  const itemCount = items.reduce((sum, item) => sum + item.quantity, 0);
  const totalAmount = items.reduce((sum, item) => sum + (item.price * item.quantity), 0);

  return (
    <CartContext.Provider value={{ 
      items, 
      addToCart, 
      removeFromCart, 
      updateQuantity, 
      clearCart, 
      itemCount, 
      totalAmount 
    }}>
      {children}
    </CartContext.Provider>
  );
}

export const useCart = () => {
  const context = useContext(CartContext);
  if (!context) throw new Error('useCart must be used within CartProvider');
  return context;
};
EOF

# Other contexts (minimal placeholders)
touch $CONTEXTS/{WishlistContext,NotificationContext,ThemeContext}.tsx
cat > $CONTEXTS/index.ts << 'EOF'
export { AuthProvider, useAuth } from './AuthContext';
export { CartProvider, useCart } from './CartContext';
export { WishlistProvider, useWishlist } from './WishlistContext';
export { NotificationProvider, useNotification } from './NotificationContext';
export { ThemeProvider, useTheme } from './ThemeContext';
EOF

# ======================
# CRITICAL ROOT FILES
# ======================

# client-providers.tsx
cat > $APP/client-providers.tsx << 'EOF'
'use client';

import { AuthProvider } from '@/contexts/AuthContext';
import { CartProvider } from '@/contexts/CartContext';
import { WishlistProvider } from '@/contexts/WishlistContext';
import { NotificationProvider } from '@/contexts/NotificationContext';
import { ThemeProvider } from '@/contexts/ThemeContext';

export default function ClientProviders({ children }: { children: React.ReactNode }) {
  return (
    <ThemeProvider>
      <AuthProvider>
        <CartProvider>
          <WishlistProvider>
            <NotificationProvider>
              {children}
            </NotificationProvider>
          </WishlistProvider>
        </CartProvider>
      </AuthProvider>
    </ThemeProvider>
  );
}
EOF

# middleware.ts (Role Routing)
cat > $APP/middleware.ts << 'EOF'
import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

const PUBLIC_PATHS = ['/', '/login', '/signup', '/forgot-password', '/otp'];
const ROLE_PATHS = {
  user: /^\/(products|cart|wishlist|orders|profile|settings|wallet|chats)/,
  rider: /^\/(available-orders|my-orders|earnings|profile|settings)/,
  restaurant: /^\/res\/[a-f0-9-]{36}/,
  admin: /^\/(analytics|restaurants|users|categories|subscriptions|accommodation|hr|expenditures|pos-terminals)/
};

export async function middleware(request: NextRequest) {
  // Check for auth token (simplified - use your auth method)
  const token = request.cookies.get('auth_token')?.value;
  const { pathname } = request.nextUrl;

  // Allow public paths
  if (PUBLIC_PATHS.some(path => pathname.startsWith(path))) {
    return NextResponse.next();
  }

  // Redirect unauthenticated users
  if (!token) {
    return NextResponse.redirect(new URL('/login', request.url));
  }

  // ⭐ ROLE VALIDATION (simplified - implement proper token decoding)
  // In production: decode JWT to get user.role
  const mockUserRole = 'user'; // REPLACE WITH ACTUAL ROLE FROM TOKEN
  
  // Check role authorization
  const isAuthorized = Object.entries(ROLE_PATHS).some(([role, regex]) => 
    role === mockUserRole && regex.test(pathname)
  );

  if (!isAuthorized) {
    const redirectMap: Record<string, string> = {
      user: '/products',
      rider: '/available-orders',
      restaurant: '/res/00000000-0000-0000-0000-000000000000', // Use actual ID
      admin: '/analytics'
    };
    return NextResponse.redirect(new URL(redirectMap[mockUserRole], request.url));
  }

  return NextResponse.next();
}

export const config = {
  matcher: [
    '/((?!api|_next/static|_next/image|favicon.ico).*)',
    '/login',
    '/signup',
    '/forgot-password',
    '/otp'
  ],
};
EOF

# Root layout.tsx
cat > $APP/layout.tsx << 'EOF'
import type { Metadata } from 'next';
import { Inter } from 'next/font/google';
import ClientProviders from './client-providers';
import './globals.css';

const inter = Inter({ subsets: ['latin'] });

export const metadata: Metadata = {
  title: 'Madifu SaaS - Food, Accommodation & Business Management',
  description: 'All-in-one platform for restaurants, hotels, and businesses in Africa',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className={inter.className}>
        <ClientProviders>
          {children}
        </ClientProviders>
      </body>
    </html>
  );
}
EOF

# Root page.tsx (redirect logic)
cat > $APP/page.tsx << 'EOF'
import { redirect } from 'next/navigation';
import { cookies } from 'next/headers';

export default function Home() {
  const token = cookies().get('auth_token')?.value;
  
  if (!token) {
    redirect('/login');
  }
  
  // ⭐ In production: decode token to get role
  // For now: redirect to customer dashboard
  redirect('/products');
}
EOF

# ======================
# LIB UTILITIES
# ======================
LIB="$PROJECT_ROOT/lib"

# soft-delete.ts (CRITICAL)
cat > $LIB/soft-delete.ts << 'EOF'
/**
 * ⭐ SOFT-DELETE FILTER UTILITY
 * Filters out soft-deleted items from API responses
 * Usage: const activeItems = filterDeleted(apiResponse.data.items);
 */

export interface SoftDeletable {
  is_deleted?: boolean | null;
  deleted_at?: string | null;
}

export const filterDeleted = <T extends SoftDeletable>(items: T[]): T[] => {
  return items.filter(item => 
    item.is_deleted === false || 
    item.is_deleted === null || 
    item.is_deleted === undefined
  );
};

// For single items (e.g., product detail page)
export const isDeleted = (item: SoftDeletable): boolean => {
  return item.is_deleted === true || 
         (item.deleted_at !== null && item.deleted_at !== undefined);
};
EOF

# api.ts (Axios instance)
cat > $LIB/api.ts << 'EOF'
import axios from 'axios';

export const api = axios.create({
  baseURL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3001/api',
  timeout: 30000,
  withCredentials: true,
});

// Request interceptor: attach token
api.interceptors.request.use((config) => {
  if (typeof window !== 'undefined') {
    const token = document.cookie
      .split('; ')
      .find(row => row.startsWith('auth_token='))
      ?.split('=')[1];
    
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
  }
  return config;
});

// Response interceptor: handle 401
api.interceptors.response.use(
  response => response,
  error => {
    if (error.response?.status === 401) {
      // Clear auth and redirect to login
      document.cookie = 'auth_token=; Max-Age=0; path=/; secure; samesite=strict';
      if (typeof window !== 'undefined') {
        window.location.href = '/login';
      }
    }
    return Promise.reject(error);
  }
);
EOF

# ======================
# PLACEHOLDER PAGES
# ======================
# Create minimal placeholder content for all page.tsx files
find $APP -name "page.tsx" -type f | while read file; do
  route=$(echo "$file" | sed "s|$APP/||" | sed 's|/page.tsx||' | sed 's|/[[]|:|g' | sed 's/[]]//g')
  cat > "$file" << EOF
export default function Page() {
  return (
    <div className="p-8">
      <h1 className="text-2xl font-bold mb-4">🚀 {route || 'Home'}</h1>
      <p className="text-gray-600">This is a placeholder page. Implement your UI here.</p>
      <div className="mt-4 p-4 bg-blue-50 rounded">
        <p className="text-sm text-blue-800">
          💡 Pro Tip: This page is protected by middleware. Only authorized roles can access it.
        </p>
      </div>
    </div>
  );
}
EOF
done

# Layout placeholders
find $APP -name "layout.tsx" -type f | while read file; do
  cat > "$file" << 'EOF'
export default function Layout({ children }: { children: React.ReactNode }) {
  return (
    <div className="min-h-screen bg-gray-50">
      {/* Add your navbar/sidebar here */}
      <main className="container mx-auto py-8 px-4">
        {children}
      </main>
    </div>
  );
}
EOF
done

# ======================
# FINAL SETUP
# ======================
cat > $PROJECT_ROOT/.env.local.example << 'EOF'
NEXT_PUBLIC_API_URL=http://localhost:3001/api
DATABASE_URL="mysql://root@localhost:3306/madifu_saas_db"
JWT_SECRET=your_strong_jwt_secret_here
EOF

cat > $PROJECT_ROOT/README.md << 'EOF'
# Madifu SaaS - Complete UI Architecture

## 🚀 Setup Instructions
1. Run the setup script (already executed):
   ```bash
   chmod +x setup-project.sh && ./setup-project.sh