import { lazy, Suspense } from 'react';
import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom';
import { Toaster } from 'sonner';
import { ErrorBoundary } from './components/ErrorBoundary';
import { Loading } from './components/ui';
import { AuthProvider } from './context/AuthContext';
import { ForgotPassword } from './pages/ForgotPassword';
import { Landing } from './pages/Landing';
import { NotFound } from './pages/NotFound';
import { ResetPassword } from './pages/ResetPassword';

// Visitors never need the admin pages, so they are loaded only when opened.
const AdminLayout = lazy(() =>
  import('./pages/admin/AdminLayout').then((m) => ({ default: m.AdminLayout }))
);
const Dashboard = lazy(() =>
  import('./pages/admin/Dashboard').then((m) => ({ default: m.Dashboard }))
);
const Products = lazy(() => import('./pages/admin/Products').then((m) => ({ default: m.Products })));
const Orders = lazy(() => import('./pages/admin/Orders').then((m) => ({ default: m.Orders })));
const People = lazy(() => import('./pages/admin/People').then((m) => ({ default: m.People })));
const Activity = lazy(() => import('./pages/admin/Activity').then((m) => ({ default: m.Activity })));
const Password = lazy(() => import('./pages/admin/Password').then((m) => ({ default: m.Password })));

// The dev server serves the site under a prefix; without it in the address, the site is at the root.
const base = window.location.pathname.startsWith(import.meta.env.BASE_URL)
  ? import.meta.env.BASE_URL
  : '/';

export default function App() {
  return (
    <ErrorBoundary>
      <AuthProvider>
        <BrowserRouter basename={base}>
          <Suspense fallback={<Loading />}>
            <Routes>
              <Route path="/" element={<Landing />} />
              <Route path="/forgot-password" element={<ForgotPassword />} />
              <Route path="/reset-password" element={<ResetPassword />} />
              <Route path="/admin" element={<AdminLayout />}>
                <Route index element={<Navigate to="dashboard" replace />} />
                <Route path="dashboard" element={<Dashboard />} />
                <Route path="products" element={<Products />} />
                <Route path="stock" element={<Navigate to="/admin/products" replace />} />
                <Route path="orders" element={<Orders />} />
                <Route path="people" element={<People />} />
                <Route path="activity" element={<Activity />} />
                <Route path="password" element={<Password />} />
              </Route>
              {/* The web app that used to live here is now the phone app. */}
              <Route path="/app/*" element={<Navigate to="/" replace />} />
              <Route path="*" element={<NotFound />} />
            </Routes>
          </Suspense>
        </BrowserRouter>
        <Toaster
          position="bottom-center"
          toastOptions={{
            style: {
              background: 'var(--ink)',
              color: 'var(--bg)',
              border: 0,
              borderRadius: 16,
              font: '600 16px/1.35 var(--font-sans)',
            },
          }}
        />
      </AuthProvider>
    </ErrorBoundary>
  );
}
