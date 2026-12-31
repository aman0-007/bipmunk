import React from 'react';
import { Button, Message } from './ui';

export class ErrorBoundary extends React.Component<
  { children: React.ReactNode },
  { hasError: boolean }
> {
  state = { hasError: false };

  static getDerivedStateFromError() {
    return { hasError: true };
  }

  componentDidCatch(error: Error, info: React.ErrorInfo) {
    console.error('Unexpected error:', error, info);
  }

  render() {
    if (!this.state.hasError) return this.props.children;
    return (
      <main className="flex min-h-dvh flex-col">
        <Message title="Something went wrong" text="Reload the page to carry on.">
          <Button onClick={() => window.location.reload()}>Reload</Button>
        </Message>
      </main>
    );
  }
}
