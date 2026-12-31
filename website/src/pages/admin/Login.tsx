import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { AuthPage } from '../../components/AuthPage';
import { Button, buttonClass, ErrorNote, Field, PasswordField } from '../../components/ui';
import { useAction } from '../../hooks/useAction';
import { getSession, getUserFromToken, loginUser, logoutUser } from '../../services/api';

export const Login: React.FC = () => {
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
    <AuthPage title="Store admin">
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
        <Link to="/forgot-password" className={buttonClass('quiet', 'w-full')}>
          Forgot your password?
        </Link>
      </form>
    </AuthPage>
  );
};
