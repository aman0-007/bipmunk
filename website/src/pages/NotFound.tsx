import React from 'react';
import { ButtonLink, Message } from '../components/ui';
import { usePageTitle } from '../hooks/usePageTitle';

export const NotFound: React.FC = () => {
  usePageTitle('Page not found');
  return (
    <main className="flex min-h-dvh flex-col">
      <Message title="This page does not exist" text="The link may be old or mistyped.">
        <ButtonLink to="/">Go to the start</ButtonLink>
      </Message>
    </main>
  );
};
