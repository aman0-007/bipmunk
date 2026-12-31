import React, { useState } from 'react';
import { toast } from 'sonner';
import { Button, Checkbox, Choice, ErrorNote, Field, Sheet } from '../../components/ui';
import { useAction } from '../../hooks/useAction';
import {
  adjustProductStock,
  createProduct,
  updateProduct,
} from '../../services/api';
import { Product } from '../../types';

interface SheetProps {
  onClose: () => void;
  onSaved: () => void;
}

/** Adds to or takes from the current stock, so sales made meanwhile are not overwritten. */
export const StockSheet: React.FC<SheetProps & { product: Product }> = ({
  product,
  onClose,
  onSaved,
}) => {
  const [direction, setDirection] = useState<'add' | 'remove'>('add');
  const [amount, setAmount] = useState('');
  const { isBusy, error, run } = useAction();

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      const delta = direction === 'add' ? Number(amount) : -Number(amount);
      const updated = await adjustProductStock(product.id, delta);
      toast.success(`${product.name}: ${updated.stockQuantity} in stock.`);
      onSaved();
    });
  };

  return (
    <Sheet title={product.name} onClose={onClose}>
      <form onSubmit={submit} className="grid gap-5">
        <p className="text-muted">{product.stockQuantity} in stock</p>
        <Choice
          label="Change"
          value={direction}
          onChange={setDirection}
          options={[
            { value: 'add', label: 'Add' },
            { value: 'remove', label: 'Take away' },
          ]}
        />
        <Field
          label="How many"
          type="number"
          inputMode="numeric"
          min={1}
          max={100000}
          step={1}
          required
          autoFocus
          value={amount}
          onChange={(event) => setAmount(event.target.value)}
        />
        {error && <ErrorNote>{error}</ErrorNote>}
        <Button type="submit" isBusy={isBusy}>
          Save
        </Button>
      </form>
    </Sheet>
  );
};

/** Adds a product, or changes one when it is given. */
export const ProductSheet: React.FC<SheetProps & { product?: Product }> = ({
  product,
  onClose,
  onSaved,
}) => {
  const [barcode, setBarcode] = useState('');
  const [name, setName] = useState(product?.name ?? '');
  const [category, setCategory] = useState(product?.category ?? '');
  const [price, setPrice] = useState(product ? product.price.toFixed(2) : '');
  const [stock, setStock] = useState('');
  const [isActive, setIsActive] = useState(product?.isActive ?? true);
  const { isBusy, error, run } = useAction();

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      const details = {
        name: name.trim(),
        category: category.trim() || 'General',
        price: Number(price),
      };
      if (product) {
        await updateProduct(product.id, { ...details, isActive });
      } else {
        await createProduct({
          ...details,
          barcode: barcode.trim(),
          stockQuantity: Number(stock),
        });
      }
      toast.success(`${details.name} saved.`);
      onSaved();
    });
  };

  return (
    <Sheet title={product ? 'Edit product' : 'Add product'} onClose={onClose}>
      <form onSubmit={submit} className="grid gap-5">
        {product ? (
          <p className="text-muted">Barcode {product.barcode}</p>
        ) : (
          <Field
            label="Barcode"
            inputMode="numeric"
            autoComplete="off"
            maxLength={255}
            required
            autoFocus
            value={barcode}
            onChange={(event) => setBarcode(event.target.value)}
          />
        )}
        <Field
          label="Name"
          autoComplete="off"
          maxLength={255}
          required
          value={name}
          onChange={(event) => setName(event.target.value)}
        />
        <Field
          label="Category"
          autoComplete="off"
          maxLength={100}
          placeholder="General"
          value={category}
          onChange={(event) => setCategory(event.target.value)}
        />
        <div className="grid grid-cols-2 gap-3">
          <Field
            label="Price (₹)"
            type="number"
            inputMode="decimal"
            min={0}
            step={0.01}
            required
            value={price}
            onChange={(event) => setPrice(event.target.value)}
          />
          {!product && (
            <Field
              label="In stock"
              type="number"
              inputMode="numeric"
              min={0}
              step={1}
              required
              value={stock}
              onChange={(event) => setStock(event.target.value)}
            />
          )}
        </div>
        {product && (
          <div>
            <Checkbox label="Shoppers can buy this" checked={isActive} onChange={setIsActive} />
            <p className="text-[15px] text-muted">
              Untick it to take the product off sale. Past receipts still show it.
            </p>
          </div>
        )}
        {error && <ErrorNote>{error}</ErrorNote>}
        <Button type="submit" isBusy={isBusy}>
          Save
        </Button>
      </form>
    </Sheet>
  );
};
