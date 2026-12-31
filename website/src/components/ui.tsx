import React, { useEffect, useId, useRef, useState } from 'react';
import { Link, LinkProps } from 'react-router-dom';
import { Eye, EyeOff, LoaderCircle, Minus, Plus, X } from 'lucide-react';

type Look = 'main' | 'dark' | 'quiet' | 'danger';

const LOOKS: Record<Look, string> = {
  main: 'bg-lime text-onlime', // One per screen: the thing most people came to do.
  dark: 'bg-ink text-bg',
  quiet: 'text-ink',
  danger: 'text-stop',
};

export const buttonClass = (look: Look, className = '') =>
  `flex min-h-14 items-center justify-center gap-2.5 rounded-2xl px-5 py-2 text-center leading-tight font-semibold transition-opacity active:opacity-70 disabled:opacity-50 ${LOOKS[look]} ${className}`;

interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  look?: Look;
  isBusy?: boolean;
}

export const Button: React.FC<ButtonProps> = ({
  look = 'main',
  isBusy = false,
  type = 'button',
  disabled,
  className,
  children,
  ...props
}) => (
  <button
    type={type}
    disabled={disabled || isBusy}
    aria-busy={isBusy}
    className={buttonClass(look, className)}
    {...props}
  >
    {isBusy && <LoaderCircle className="size-5 shrink-0 animate-spin" aria-hidden="true" />}
    {children}
  </button>
);

export const ButtonLink: React.FC<LinkProps & { look?: Look }> = ({
  look = 'main',
  className,
  ...props
}) => <Link className={buttonClass(look, className)} {...props} />;

const ICON_BUTTON =
  'grid size-12 shrink-0 place-items-center rounded-2xl transition-opacity active:opacity-60 disabled:opacity-40';

export const IconButton: React.FC<
  React.ButtonHTMLAttributes<HTMLButtonElement> & { label: string }
> = ({ label, className = '', ...props }) => (
  <button type="button" aria-label={label} className={`${ICON_BUTTON} ${className}`} {...props} />
);

export const Stepper: React.FC<{
  name: string;
  quantity: number;
  onChange: (quantity: number) => void;
}> = ({ name, quantity, onChange }) => (
  <div className="-mr-3.5 flex shrink-0 items-center">
    <IconButton label={`One less ${name}`} onClick={() => onChange(quantity - 1)}>
      <Minus className="size-5" />
    </IconButton>
    <span className="min-w-6 text-center font-semibold" aria-live="polite">
      {quantity}
    </span>
    <IconButton label={`One more ${name}`} onClick={() => onChange(quantity + 1)}>
      <Plus className="size-5" />
    </IconButton>
  </div>
);

interface FieldProps extends React.InputHTMLAttributes<HTMLInputElement> {
  label: string;
  hint?: string;
  /** Something shown inside the field at its end. */
  end?: React.ReactNode;
}

export const FIELD_CLASS =
  'min-h-14 w-full rounded-2xl border border-field bg-bg px-4 text-ink placeholder:text-muted';

export const Field: React.FC<FieldProps> = ({ label, hint, end, ...props }) => {
  const id = useId();
  return (
    <div>
      <label htmlFor={id} className="mb-1.5 block text-[15px] font-semibold">
        {label}
      </label>
      <div className="relative">
        <input
          id={id}
          aria-describedby={hint ? `${id}-hint` : undefined}
          className={`${FIELD_CLASS} ${end ? 'pr-14' : ''}`}
          {...props}
        />
        {end && <div className="absolute inset-y-0 right-1 grid place-items-center">{end}</div>}
      </div>
      {hint && (
        <p id={`${id}-hint`} className="mt-1.5 text-[15px] text-muted">
          {hint}
        </p>
      )}
    </div>
  );
};

export const PasswordField: React.FC<FieldProps & { isNew?: boolean }> = ({
  isNew = false,
  ...props
}) => {
  const [isShown, setIsShown] = useState(false);
  const Icon = isShown ? EyeOff : Eye;
  return (
    <Field
      type={isShown ? 'text' : 'password'}
      autoComplete={isNew ? 'new-password' : 'current-password'}
      hint={isNew ? 'At least 8 characters.' : undefined}
      minLength={isNew ? 8 : undefined}
      maxLength={72}
      required
      end={
        <IconButton
          label={isShown ? 'Hide password' : 'Show password'}
          onClick={() => setIsShown(!isShown)}
        >
          <Icon className="size-5" />
        </IconButton>
      }
      {...props}
    />
  );
};

/** A radio group drawn as a row of choices. */
export function Choice<T extends string>({
  label,
  options,
  value,
  onChange,
}: {
  label: string;
  options: { value: NoInfer<T>; label: string }[];
  value: T;
  onChange: (value: T) => void;
}) {
  const name = useId();
  return (
    <fieldset>
      <legend className="mb-1.5 text-[15px] font-semibold">{label}</legend>
      <div className="flex gap-1 rounded-2xl bg-surface p-1">
        {options.map((option) => (
          <label
            key={option.value}
            className="flex min-h-12 flex-1 cursor-pointer items-center justify-center rounded-xl px-3 text-muted has-checked:bg-ink has-checked:font-semibold has-checked:text-bg has-focus-visible:outline-3 has-focus-visible:outline-offset-2 has-focus-visible:outline-ink"
          >
            <input
              type="radio"
              name={name}
              className="sr-only"
              checked={value === option.value}
              onChange={() => onChange(option.value)}
            />
            {option.label}
          </label>
        ))}
      </div>
    </fieldset>
  );
}

export const Checkbox: React.FC<{
  label: string;
  checked: boolean;
  onChange: (checked: boolean) => void;
}> = ({ label, checked, onChange }) => (
  <label className="flex min-h-12 cursor-pointer items-center gap-3">
    <input
      type="checkbox"
      className="size-6 shrink-0 accent-ink"
      checked={checked}
      onChange={(event) => onChange(event.target.checked)}
    />
    {label}
  </label>
);

export const ErrorNote: React.FC<{ children: React.ReactNode }> = ({ children }) => (
  <p role="alert" className="font-semibold text-stop">
    {children}
  </p>
);

export const Loading: React.FC = () => (
  <div role="status" className="grid flex-1 place-items-center py-16 text-muted">
    <LoaderCircle className="size-7 animate-spin" aria-hidden="true" />
    <span className="sr-only">Loading</span>
  </div>
);

/** What a page shows in place of its content: nothing here, or something went wrong. */
export const Message: React.FC<{
  picture?: React.ReactNode;
  title: string;
  text?: string;
  children?: React.ReactNode;
}> = ({ picture, title, text, children }) => (
  <div className="flex flex-1 flex-col items-center justify-center px-6 py-12 text-center">
    {picture && <div className="mb-6">{picture}</div>}
    <h2>{title}</h2>
    {text && <p className="mt-1 max-w-xs text-balance text-muted">{text}</p>}
    {children && <div className="mt-4">{children}</div>}
  </div>
);

export const LoadFailed: React.FC<{ error: string; onRetry: () => void }> = ({
  error,
  onRetry,
}) => (
  <Message title="That did not load" text={error}>
    <Button look="quiet" className="underline underline-offset-4" onClick={onRetry}>
      Try again
    </Button>
  </Message>
);

/** A panel over the page: at the bottom on phones, in the middle on larger screens. */
export const Sheet: React.FC<{
  title: string;
  onClose: () => void;
  children: React.ReactNode;
}> = ({ title, onClose, children }) => {
  const ref = useRef<HTMLDialogElement>(null);
  const titleId = useId();

  useEffect(() => {
    const dialog = ref.current;
    dialog?.showModal();
    return () => dialog?.close();
  }, []);

  return (
    <dialog
      ref={ref}
      aria-labelledby={titleId}
      onCancel={(event) => {
        event.preventDefault();
        onClose();
      }}
      onClick={(event) => event.target === event.currentTarget && onClose()}
      className="mt-auto max-h-[92dvh] w-full max-w-full overflow-y-auto rounded-t-3xl bg-bg text-ink sm:m-auto sm:max-w-md sm:rounded-3xl"
    >
      <div className="p-6 pt-3 pb-[max(1.5rem,env(safe-area-inset-bottom))]">
        <div className="mb-3 flex items-center justify-between gap-4">
          <h2 id={titleId}>{title}</h2>
          <IconButton label="Close" className="-mr-3" onClick={onClose}>
            <X />
          </IconButton>
        </div>
        {children}
      </div>
    </dialog>
  );
};

/** One line of a sum: a label and an amount. */
export const Line: React.FC<{ label: string; value: string; className?: string }> = ({
  label,
  value,
  className = '',
}) => (
  <div className={`flex items-baseline justify-between gap-4 ${className}`}>
    <span>{label}</span>
    <span>{value}</span>
  </div>
);
