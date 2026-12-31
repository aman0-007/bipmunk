import React, { useEffect } from 'react';
import { NavLink, Outlet } from 'react-router-dom';
import {
  ChartNoAxesColumn,
  History,
  KeyRound,
  LogOut,
  LucideIcon,
  Package,
  ReceiptText,
  UserCog,
} from 'lucide-react';
import { Wordmark } from '../../components/brand';
import { IconButton } from '../../components/ui';
import { useAuth } from '../../context/AuthContext';
import { Login } from './Login';

const LINKS: { to: string; label: string; icon: LucideIcon }[] = [
  { to: '/admin/dashboard', label: 'Dashboard', icon: ChartNoAxesColumn },
  { to: '/admin/orders', label: 'Orders', icon: ReceiptText },
  { to: '/admin/products', label: 'Products', icon: Package },
  { to: '/admin/people', label: 'People', icon: UserCog },
  { to: '/admin/activity', label: 'Activity', icon: History },
];

const SIDE_ROW = 'hidden min-h-12 items-center gap-3 rounded-xl px-3.5 text-base lg:flex';

/** The admin pages, or the sign-in when there is no admin: a side menu on wide screens, the same links along the top on phones. */
export const AdminLayout: React.FC = () => {
  const { user, logout } = useAuth();

  useEffect(() => {
    const robots = document.createElement('meta');
    robots.name = 'robots';
    robots.content = 'noindex, nofollow';
    document.head.append(robots);
    return () => robots.remove();
  }, []);

  if (user?.role !== 'Admin') return <Login />;

  return (
    <div className="min-h-dvh lg:flex">
      <div className="flex flex-col bg-surface px-4 pt-4 lg:sticky lg:top-0 lg:h-dvh lg:w-56 lg:shrink-0 lg:gap-6 lg:py-6">
        <div className="flex items-center justify-between lg:pl-1.5">
          <Wordmark />
          <div className="flex lg:hidden">
            <NavLink
              to="/admin/password"
              aria-label="Change password"
              className="grid size-12 place-items-center rounded-2xl"
            >
              <KeyRound />
            </NavLink>
            <IconButton label="Sign out" onClick={logout}>
              <LogOut />
            </IconButton>
          </div>
        </div>
        <nav
          aria-label="Admin"
          className="-mx-4 flex overflow-x-auto px-3 py-2 lg:mx-0 lg:flex-1 lg:flex-col lg:gap-1 lg:overflow-visible lg:px-0 lg:py-0"
        >
          {LINKS.map(({ to, label, icon: Icon }) => (
            <NavLink
              key={to}
              to={to}
              className="flex min-h-12 flex-1 items-center justify-center gap-3 rounded-xl px-2 text-base aria-[current=page]:bg-bg aria-[current=page]:font-semibold lg:flex-none lg:justify-start lg:px-3.5"
            >
              <Icon className="hidden size-5 sm:block" aria-hidden="true" />
              {label}
            </NavLink>
          ))}
          <NavLink
            to="/admin/password"
            className={`${SIDE_ROW} mt-auto aria-[current=page]:bg-bg aria-[current=page]:font-semibold`}
          >
            <KeyRound className="size-5" aria-hidden="true" />
            Password
          </NavLink>
          <button type="button" className={SIDE_ROW} onClick={logout}>
            <LogOut className="size-5" aria-hidden="true" />
            Sign out
          </button>
        </nav>
      </div>
      <main className="min-w-0 flex-1 px-6 py-6 lg:px-11 lg:py-9">
        <Outlet />
      </main>
    </div>
  );
};
