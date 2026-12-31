import React, { useEffect, useState } from 'react';
import { toast } from 'sonner';
import { Barcode } from '../../components/Barcode';
import { ProductPicture } from '../../components/store';
import { Button, Checkbox, Choice, ErrorNote, Field, Sheet } from '../../components/ui';
import { useAction } from '../../hooks/useAction';
import {
  adjustProductStock,
  createProduct,
  removeProduct,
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

/** The categories that the app has drawings for. Any other name works too. */
const CATEGORIES = [
  'Fruit and vegetables',
  'Dairy',
  'Eggs and bread',
  'Rice and grains',
  'Atta and flour',
  'Dal and pulses',
  'Oil and ghee',
  'Salt and masala',
  'Sugar and jaggery',
  'Tea and coffee',
  'Health drinks',
  'Biscuits',
  'Chips and namkeen',
  'Noodles and breakfast',
  'Spreads and sauces',
  'Chocolate and sweets',
  'Cold drinks',
  'Water and soda',
  'Personal care',
  'Home care',
  'Stationery',
];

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
  const [drawn, setDrawn] = useState({ name, category });
  const [isActive, setIsActive] = useState(product?.isActive ?? true);
  const [isRemoving, setIsRemoving] = useState(false);
  const { isBusy, error, run } = useAction();

  // The drawing follows once the typing stops.
  useEffect(() => {
    const timer = window.setTimeout(() => setDrawn({ name, category }), 400);
    return () => window.clearTimeout(timer);
  }, [name, category]);

  if (product && isRemoving) {
    const remove = () =>
      run(async () => {
        await removeProduct(product.id);
        toast.success(`${product.name} removed.`);
        onSaved();
      });
    return (
      <Sheet title={`Remove ${product.name}?`} onClose={onClose}>
        <div className="grid gap-5">
          <p className="text-muted">
            Shoppers can no longer buy it. Past receipts still show it, and you can put it back on
            sale later.
          </p>
          {error && <ErrorNote>{error}</ErrorNote>}
          <div className="grid gap-1.5">
            <Button look="dark" isBusy={isBusy} onClick={remove}>
              Remove product
            </Button>
            <Button look="quiet" onClick={() => setIsRemoving(false)}>
              Go back
            </Button>
          </div>
        </div>
      </Sheet>
    );
  }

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
        <ProductPicture {...drawn} className="mx-auto size-32" />
        {product ? (
          <Barcode code={product.barcode} />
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
          list="categories"
          value={category}
          onChange={(event) => setCategory(event.target.value)}
        />
        <datalist id="categories">
          {CATEGORIES.map((name) => (
            <option key={name} value={name} />
          ))}
        </datalist>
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
            <Checkbox label="On sale" checked={isActive} onChange={setIsActive} />
            <p className="text-[15px] text-muted">
              When off, shoppers cannot buy it. Past receipts still show it.
            </p>
          </div>
        )}
        {error && <ErrorNote>{error}</ErrorNote>}
        <div className="grid gap-1.5">
          <Button type="submit" isBusy={isBusy}>
            Save
          </Button>
          {product?.isActive && (
            <Button look="danger" onClick={() => setIsRemoving(true)}>
              Remove product
            </Button>
          )}
        </div>
      </form>
    </Sheet>
  );
};
