import React, { useState } from 'react';
import { AuthPage } from '../components/AuthPage';
import { Button, ErrorNote, Field } from '../components/ui';
import { useAction } from '../hooks/useAction';
import { forgotPassword } from '../services/api';

export const ForgotPassword: React.FC = () => {
  const [email, setEmail] = useState('');
  const [isSent, setIsSent] = useState(false);
  const { isBusy, error, run } = useAction();

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      await forgotPassword(email);
      setIsSent(true);
    });
  };

  if (isSent) {
    return (
      <AuthPage
        title="Check your email"
        text={`If ${email.trim()} has an account, a link to choose a new password is on its way. It works for 30 minutes.`}
      />
    );
  }
  return (
    <AuthPage
      title="Forgot your password?"
      text="Enter your email and we will send you a link to choose a new one."
    >
      <form onSubmit={submit} className="grid gap-5">
        <Field
          label="Email"
          type="email"
          autoComplete="username"
          required
          value={email}
          onChange={(event) => setEmail(event.target.value)}
        />
        {error && <ErrorNote>{error}</ErrorNote>}
        <Button type="submit" isBusy={isBusy}>
          Send link
        </Button>
      </form>
    </AuthPage>
  );
};
