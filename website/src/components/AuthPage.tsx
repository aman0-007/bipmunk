import React from 'react';
import { usePageTitle } from '../hooks/usePageTitle';
import { AppIcon } from './brand';

/** The shared shape of the sign-in and password pages. */
export const AuthPage: React.FC<{ title: string; text?: string; children?: React.ReactNode }> = ({
  title,
  text,
  children,
}) => {
  usePageTitle(title);
  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col justify-center px-6 py-10">
      <AppIcon size={64} />
      <h1 className="mt-6">{title}</h1>
      {text && <p className="mt-2 text-muted">{text}</p>}
      <div className="mt-6">{children}</div>
    </main>
  );
};
