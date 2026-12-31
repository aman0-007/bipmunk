import React, { useCallback, useEffect, useState } from 'react';
import { Plus, Search } from 'lucide-react';
import { Checkbox, FIELD_CLASS, Button, LoadFailed, Loading, Message } from '../../components/ui';
import { Pager, ProductPicture, RowButton, StoreHead, Table } from '../../components/store';
import { useLoad } from '../../hooks/useLoad';
import { money } from '../../lib/format';
import { getProducts } from '../../services/api';
import { LOW_STOCK, Product } from '../../types';
import { ProductSheet, StockSheet } from './ProductSheets';

const PAGE_SIZE = 50;

const COLUMNS = [
  { label: 'Product' },
  { label: 'Barcode', className: 'text-left hidden md:table-cell' },
  { label: 'Category', className: 'text-left hidden lg:table-cell' },
  { label: 'Price', className: 'text-right hidden sm:table-cell' },
  { label: 'In stock', className: 'text-right' },
  { label: 'Change stock', className: 'text-right', isHidden: true },
];

type Open = { sheet: 'new' } | { sheet: 'edit' | 'stock'; product: Product } | null;

export const Products: React.FC = () => {
  const [typed, setTyped] = useState('');
  const [query, setQuery] = useState({ search: '', page: 1, includeInactive: false });
  const [open, setOpen] = useState<Open>(null);

  // Search once the typing stops.
  useEffect(() => {
    const search = typed.trim();
    if (search === query.search) return;
    const timer = window.setTimeout(() => setQuery((old) => ({ ...old, search, page: 1 })), 300);
    return () => window.clearTimeout(timer);
  }, [typed, query.search]);

  const { data, error, isLoading, reload } = useLoad(
    useCallback(
      () => getProducts({ ...query, search: query.search || undefined, pageSize: PAGE_SIZE }),
      [query]
    )
  );

  const low = data?.items.filter((item) => item.isActive && item.stockQuantity < LOW_STOCK).length;
  const summary =
    low &&
    `${low} ${low === 1 ? 'product is' : 'products are'} running low${
      data.totalPages > 1 ? ' on this page' : ''
    }`;

  const saved = () => {
    setOpen(null);
    reload();
  };

  return (
    <>
      <StoreHead title="Products" text={summary || undefined}>
        <Button className="min-h-12! text-base" onClick={() => setOpen({ sheet: 'new' })}>
          <Plus className="size-5" aria-hidden="true" />
          Add product
        </Button>
      </StoreHead>

      <div className="mb-4 flex flex-wrap items-center gap-x-6 gap-y-2">
        <div className="relative w-full sm:w-80">
          <Search
            className="pointer-events-none absolute top-1/2 left-4 size-5 -translate-y-1/2 text-muted"
            aria-hidden="true"
          />
          <input
            type="search"
            aria-label="Search products"
            placeholder="Name, barcode or category"
            className={`${FIELD_CLASS} min-h-12! pl-11!`}
            value={typed}
            onChange={(event) => setTyped(event.target.value)}
          />
        </div>
        <Checkbox
          label="Show products off sale"
          checked={query.includeInactive}
          onChange={(includeInactive) => setQuery({ ...query, includeInactive, page: 1 })}
        />
      </div>

      {error ? (
        <LoadFailed error={error} onRetry={reload} />
      ) : !data ? (
        <Loading />
      ) : data.items.length === 0 ? (
        <Message
          title={query.search ? 'No match' : 'No products yet'}
          text={query.search ? 'Try another name or barcode.' : 'Add your first one.'}
        />
      ) : (
        <>
          <Table label="Products" columns={COLUMNS} isStale={isLoading}>
            {data.items.map((product) => (
              <tr key={product.id} className="border-b border-line">
                <th scope="row" className="text-left font-semibold">
                  <span className="flex items-center gap-3 sm:gap-4">
                    <ProductPicture
                      name={product.name}
                      category={product.category}
                      className="size-10 max-[359px]:hidden sm:size-12"
                    />
                    <RowButton
                      className="text-left no-underline! hover:underline!"
                      aria-label={`Edit ${product.name}`}
                      onClick={() => setOpen({ sheet: 'edit', product })}
                    >
                      {product.name}
                      {!product.isActive && (
                        <span className="font-medium text-muted"> (off sale)</span>
                      )}
                      <span className="block text-sm font-medium text-muted md:hidden">
                        {product.barcode}
                      </span>
                      <span className="block text-sm sm:hidden">{money(product.price)}</span>
                    </RowButton>
                  </span>
                </th>
                <td className="hidden md:table-cell">{product.barcode}</td>
                <td className="hidden lg:table-cell">{product.category}</td>
                <td className="hidden text-right sm:table-cell">{money(product.price)}</td>
                <td className="text-right whitespace-nowrap">
                  {product.stockQuantity < LOW_STOCK ? (
                    <span className="font-bold text-stop">{product.stockQuantity} left</span>
                  ) : (
                    product.stockQuantity
                  )}
                </td>
                <td className="text-right">
                  <RowButton
                    aria-label={`Restock ${product.name}`}
                    onClick={() => setOpen({ sheet: 'stock', product })}
                  >
                    Restock
                  </RowButton>
                </td>
              </tr>
            ))}
          </Table>
          <Pager result={data} onPage={(page) => setQuery({ ...query, page })} />
        </>
      )}

      {open?.sheet === 'stock' && (
        <StockSheet product={open.product} onClose={() => setOpen(null)} onSaved={saved} />
      )}
      {(open?.sheet === 'new' || open?.sheet === 'edit') && (
        <ProductSheet
          product={open.sheet === 'edit' ? open.product : undefined}
          onClose={() => setOpen(null)}
          onSaved={saved}
        />
      )}
    </>
  );
};
