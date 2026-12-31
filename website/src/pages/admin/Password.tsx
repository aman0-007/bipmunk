import React, { useState } from 'react';
import { toast } from 'sonner';
import { StoreHead } from '../../components/store';
import { Button, ErrorNote, PasswordField } from '../../components/ui';
import { useAuth } from '../../context/AuthContext';
import { useAction } from '../../hooks/useAction';
import { changePassword } from '../../services/api';

export const Password: React.FC = () => {
  const { user } = useAuth();
  const [current, setCurrent] = useState('');
  const [next, setNext] = useState('');
  const { isBusy, error, run } = useAction();

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      await changePassword(current, next);
      toast.success('Password saved. Sign in with it now.');
    });
  };

  return (
    <>
      <StoreHead title="Change password" text="You will be signed out on every device." />
      <form onSubmit={submit} className="grid max-w-md gap-5">
        {/* Tells password managers which account this is for. */}
        <input type="hidden" autoComplete="username" value={user?.email ?? ''} readOnly />
        <PasswordField
          label="Current password"
          value={current}
          onChange={(event) => setCurrent(event.target.value)}
        />
        <PasswordField
          label="New password"
          isNew
          value={next}
          onChange={(event) => setNext(event.target.value)}
        />
        {error && <ErrorNote>{error}</ErrorNote>}
        <Button type="submit" isBusy={isBusy}>
          Save password
        </Button>
      </form>
    </>
  );
};
