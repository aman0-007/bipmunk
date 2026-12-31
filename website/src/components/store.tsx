import React from 'react';
import { ChevronLeft, ChevronRight } from 'lucide-react';
import { PagedResult } from '../types';
import { usePageTitle } from '../hooks/usePageTitle';
import { pictureUrl } from '../services/api';
import { FIELD_CLASS, IconButton } from './ui';

// Shared parts of the store pages.

/** The same square as in the app. The backdrop shows while the drawing loads, or when it cannot. */
export const ProductPicture: React.FC<{ name: string; category: string; className: string }> = ({
  name,
  category,
  className,
}) => (
  <span className={`block shrink-0 overflow-hidden rounded-xl bg-[#e6e2d6] ${className}`}>
    <img
      key={`${name}/${category}`}
      src={pictureUrl(name, category)}
      alt=""
      loading="lazy"
      className="size-full"
      onError={(event) => (event.currentTarget.hidden = true)}
    />
  </span>
);

export const StoreHead: React.FC<{
  title: string;
  text?: string;
  children?: React.ReactNode;
}> = ({ title, text, children }) => {
  usePageTitle(title);
  return (
    <div className="mb-6 flex flex-wrap items-center justify-between gap-4">
      <div>
        <h1 className="lg:text-[32px]">{title}</h1>
        <p className="mt-1 min-h-6 text-muted">{text}</p>
      </div>
      {children}
    </div>
  );
};

export const Pager: React.FC<{
  result: PagedResult<unknown>;
  onPage: (page: number) => void;
}> = ({ result: { page, totalPages, hasNextPage, hasPreviousPage }, onPage }) =>
  totalPages > 1 ? (
    <nav aria-label="Pages" className="mt-4 flex items-center justify-end gap-2">
      <IconButton label="Previous page" disabled={!hasPreviousPage} onClick={() => onPage(page - 1)}>
        <ChevronLeft />
      </IconButton>
      <span>
        {page} of {totalPages}
      </span>
      <IconButton label="Next page" disabled={!hasNextPage} onClick={() => onPage(page + 1)}>
        <ChevronRight />
      </IconButton>
    </nav>
  ) : null;

export const Filter: React.FC<{
  label: string;
  value: string;
  options: { value: string; label: string }[];
  onChange: (value: string) => void;
}> = ({ label, value, options, onChange }) => (
  <label className="flex max-w-full items-center gap-3">
    <span className="text-muted">{label}</span>
    <select
      className={`${FIELD_CLASS} min-h-12! w-auto! min-w-0`}
      value={value}
      onChange={(event) => onChange(event.target.value)}
    >
      {options.map((option) => (
        <option key={option.value} value={option.value}>
          {option.label}
        </option>
      ))}
    </select>
  </label>
);

/** On small screens some columns are hidden and the first cell repeats what they say. */
export interface Column {
  label: string;
  className?: string;
  /** The heading is read out but not shown. */
  isHidden?: boolean;
}

export const Table: React.FC<{
  label: string;
  columns: Column[];
  isStale: boolean;
  children: React.ReactNode;
}> = ({ label, columns, isStale, children }) => (
  <table
    aria-label={label}
    aria-busy={isStale}
    className={`w-full border-collapse text-base transition-opacity [&_td]:py-2 [&_td]:pl-4 [&_th]:py-2 [&_th:not(:first-child)]:pl-4 ${isStale ? 'opacity-50' : ''}`}
  >
    <thead>
      <tr className="border-b border-line text-sm text-muted">
        {columns.map((column) => (
          <th
            key={column.label}
            scope="col"
            className={`font-medium ${column.className ?? 'text-left'}`}
          >
            {column.isHidden ? <span className="sr-only">{column.label}</span> : column.label}
          </th>
        ))}
      </tr>
    </thead>
    <tbody>{children}</tbody>
  </table>
);

/** The underlined text button used inside tables. */
export const RowButton: React.FC<React.ButtonHTMLAttributes<HTMLButtonElement>> = ({
  className = '',
  ...props
}) => (
  <button
    type="button"
    className={`min-h-12 font-semibold underline decoration-1 underline-offset-4 ${className}`}
    {...props}
  />
);
