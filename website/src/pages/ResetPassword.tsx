import React, { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { AuthPage } from '../components/AuthPage';
import { openAppUrl } from '../components/DownloadButton';
import { Button, buttonClass, ErrorNote, PasswordField } from '../components/ui';
import { useAction } from '../hooks/useAction';
import { resetPassword } from '../services/api';

/** Opened from the link in the reset email, which carries the code after the #. */
export const ResetPassword: React.FC = () => {
  const [token] = useState(() => new URLSearchParams(window.location.hash.slice(1)).get('token'));
  const [password, setPassword] = useState('');
  const [isDone, setIsDone] = useState(false);
  const { isBusy, error, run } = useAction();

  // Keeps the code out of the browser's history.
  useEffect(() => {
    window.history.replaceState(window.history.state, '', window.location.pathname);
  }, []);

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      await resetPassword(token!, password);
      setIsDone(true);
    });
  };

  if (isDone) {
    return (
      <AuthPage title="Password saved" text="You can sign in with it now.">
        {/android/i.test(navigator.userAgent) && (
          <a href={openAppUrl()} className={buttonClass('main', 'w-full')}>
            Open the app
          </a>
        )}
      </AuthPage>
    );
  }
  if (!token) {
    return (
      <AuthPage title="This link is not complete" text="Open it from the email again, or ask for a new one.">
        <Link to="/forgot-password" className={buttonClass('main', 'w-full')}>
          Ask for a new link
        </Link>
      </AuthPage>
    );
  }
  return (
    <AuthPage title="Choose a new password" text="You will be signed out on every device.">
      <form onSubmit={submit} className="grid gap-5">
        <PasswordField
          label="New password"
          isNew
          value={password}
          onChange={(event) => setPassword(event.target.value)}
        />
        {error && <ErrorNote>{error}</ErrorNote>}
        <Button type="submit" isBusy={isBusy}>
          Save password
        </Button>
        {error && (
          <Link to="/forgot-password" className={buttonClass('quiet', 'w-full')}>
            Ask for a new link
          </Link>
        )}
      </form>
    </AuthPage>
  );
};
