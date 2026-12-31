import React, { useState } from 'react';
import { toast } from 'sonner';
import { StoreHead } from '../../components/store';
import { Button, Choice, ErrorNote, Field } from '../../components/ui';
import { useAction } from '../../hooks/useAction';
import { setUserRole } from '../../services/api';

export const People: React.FC = () => {
  const [email, setEmail] = useState('');
  const [role, setRole] = useState<'Staff' | 'Shopper'>('Staff');
  const { isBusy, error, run } = useAction();

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      await setUserRole(email.trim(), role);
      toast.success(`${email.trim()} is now ${role === 'Staff' ? 'staff' : 'a shopper'}.`);
      setEmail('');
    });
  };

  return (
    <>
      <StoreHead title="People" text="Choose who can check exit passes at the door." />
      <form onSubmit={submit} className="grid max-w-md gap-5">
        <Field
          label="Email"
          hint="They need an account first."
          type="email"
          autoComplete="off"
          maxLength={255}
          required
          value={email}
          onChange={(event) => setEmail(event.target.value)}
        />
        <Choice
          label="Role"
          value={role}
          onChange={setRole}
          options={[
            { value: 'Staff', label: 'Staff' },
            { value: 'Shopper', label: 'Shopper' },
          ]}
        />
        <p className="text-muted">
          {role === 'Staff' ? 'They can check exit passes.' : 'They can only shop.'} The change signs
          them out, so they need to sign in again.
        </p>
        {error && <ErrorNote>{error}</ErrorNote>}
        <Button type="submit" isBusy={isBusy}>
          Save
        </Button>
      </form>
    </>
  );
};
