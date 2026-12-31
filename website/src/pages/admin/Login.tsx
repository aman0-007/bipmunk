import React, { useState } from 'react';
import { AppIcon } from '../../components/brand';
import { Button, ErrorNote, Field, PasswordField } from '../../components/ui';
import { useAction } from '../../hooks/useAction';
import { usePageTitle } from '../../hooks/usePageTitle';
import { getSession, getUserFromToken, loginUser, logoutUser } from '../../services/api';

export const Login: React.FC = () => {
  usePageTitle('Admin');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const { isBusy, error, run } = useAction();

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      await loginUser(email, password);
      const token = getSession()?.accessToken;
      if (token && getUserFromToken(token)?.role !== 'Admin') {
        logoutUser();
        throw new Error('This page is for store admins. Use the app to shop or check passes.');
      }
    });
  };

  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col justify-center px-6 py-10">
      <AppIcon size={64} />
      <h1 className="mt-6 mb-6">Store admin</h1>
      <form onSubmit={submit} className="grid gap-5">
        <Field
          label="Email"
          type="email"
          autoComplete="username"
          required
          value={email}
          onChange={(event) => setEmail(event.target.value)}
        />
        <PasswordField
          label="Password"
          value={password}
          onChange={(event) => setPassword(event.target.value)}
        />
        {error && <ErrorNote>{error}</ErrorNote>}
        <Button type="submit" isBusy={isBusy}>
          Sign in
        </Button>
      </form>
    </main>
  );
};
