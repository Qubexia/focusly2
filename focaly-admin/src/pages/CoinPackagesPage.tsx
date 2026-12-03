import { Coins, Loader2, Pencil, Plus } from 'lucide-react';
import { useState } from 'react';
import { toast } from 'sonner';

import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from '@/components/ui/dialog';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import { Skeleton } from '@/components/ui/skeleton';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import { useCoinPackages, usePlatformSettings, useSaveCoinPackage } from '@/hooks/admin';
import { apiErrorMessage } from '@/lib/api';
import { formatMoney, formatNumber } from '@/lib/utils';
import type { CoinPackage, CoinPackageInput } from '@/types/api';

/** A package being edited, or `null` for a new one. */
type Editing = { pkg: CoinPackage | null } | null;

export function CoinPackagesPage(): JSX.Element {
  const { data: packages, isLoading } = useCoinPackages();
  const { data: settings } = usePlatformSettings();
  const save = useSaveCoinPackage();
  const [editing, setEditing] = useState<Editing>(null);

  const currency = settings?.pricing.currency ?? 'EGP';

  const toggleActive = (pkg: CoinPackage): void => {
    save.mutate(
      { id: pkg.id, input: { isActive: !pkg.isActive } },
      {
        onSuccess: () =>
          toast.success(pkg.isActive ? 'Package hidden from the store' : 'Package is on sale'),
        onError: (e) => toast.error(apiErrorMessage(e)),
      },
    );
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h1 className="flex items-center gap-2 text-2xl font-bold">
            <Coins className="h-6 w-6" /> Coin packages
          </h1>
          <p className="text-sm text-muted-foreground">
            What students can buy in the app. Packages are never deleted (past purchases point at
            them) — hide one to take it off the store.
          </p>
        </div>
        <Button onClick={() => setEditing({ pkg: null })}>
          <Plus className="h-4 w-4" /> New package
        </Button>
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="text-base">Packages</CardTitle>
          <CardDescription>
            The store shows active packages, ordered by “Order” then price.
          </CardDescription>
        </CardHeader>
        <CardContent>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Name</TableHead>
                <TableHead className="text-right">Coins</TableHead>
                <TableHead className="text-right">Price</TableHead>
                <TableHead className="text-right">Per coin</TableHead>
                <TableHead>Badge</TableHead>
                <TableHead className="text-right">Order</TableHead>
                <TableHead>Status</TableHead>
                <TableHead className="text-right">Actions</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {isLoading ? (
                Array.from({ length: 3 }).map((_, i) => (
                  <TableRow key={i}>
                    <TableCell colSpan={8}>
                      <Skeleton className="h-6 w-full" />
                    </TableCell>
                  </TableRow>
                ))
              ) : packages && packages.length > 0 ? (
                packages.map((pkg) => (
                  <TableRow key={pkg.id} className={pkg.isActive ? '' : 'opacity-60'}>
                    <TableCell>
                      <div className="font-medium" dir="rtl">
                        {pkg.nameAr}
                      </div>
                      <div className="text-xs text-muted-foreground">{pkg.nameEn}</div>
                    </TableCell>
                    <TableCell className="text-right font-medium">
                      {formatNumber(pkg.coins)}
                    </TableCell>
                    <TableCell className="text-right">
                      {formatMoney(pkg.priceCents, currency)}
                    </TableCell>
                    <TableCell className="text-right text-muted-foreground">
                      {formatMoney(Math.round(pkg.priceCents / pkg.coins), currency)}
                    </TableCell>
                    <TableCell>
                      {pkg.badge ? (
                        <Badge variant="outline" dir="auto">
                          {pkg.badge}
                        </Badge>
                      ) : (
                        '—'
                      )}
                    </TableCell>
                    <TableCell className="text-right">{pkg.sortOrder}</TableCell>
                    <TableCell>
                      {pkg.isActive ? (
                        <Badge variant="success">On sale</Badge>
                      ) : (
                        <Badge variant="secondary">Hidden</Badge>
                      )}
                    </TableCell>
                    <TableCell className="space-x-1 whitespace-nowrap text-right">
                      <Button variant="ghost" size="sm" onClick={() => setEditing({ pkg })}>
                        <Pencil className="h-3.5 w-3.5" /> Edit
                      </Button>
                      <Button
                        variant="outline"
                        size="sm"
                        disabled={save.isPending}
                        onClick={() => toggleActive(pkg)}
                      >
                        {pkg.isActive ? 'Hide' : 'Put on sale'}
                      </Button>
                    </TableCell>
                  </TableRow>
                ))
              ) : (
                <TableRow>
                  <TableCell colSpan={8} className="py-10 text-center text-muted-foreground">
                    No packages yet. Students cannot buy coins until you add one.
                  </TableCell>
                </TableRow>
              )}
            </TableBody>
          </Table>
        </CardContent>
      </Card>

      {editing ? (
        <PackageDialog
          pkg={editing.pkg}
          currency={currency}
          saving={save.isPending}
          onClose={() => setEditing(null)}
          onSave={(input) =>
            save.mutate(
              { id: editing.pkg?.id, input },
              {
                onSuccess: () => {
                  toast.success(editing.pkg ? 'Package updated' : 'Package created');
                  setEditing(null);
                },
                onError: (e) => toast.error(apiErrorMessage(e)),
              },
            )
          }
        />
      ) : null}
    </div>
  );
}

interface PackageDialogProps {
  pkg: CoinPackage | null;
  currency: string;
  saving: boolean;
  onClose: () => void;
  onSave: (input: CoinPackageInput) => void;
}

function PackageDialog({ pkg, currency, saving, onClose, onSave }: PackageDialogProps): JSX.Element {
  const [nameAr, setNameAr] = useState(pkg?.nameAr ?? '');
  const [nameEn, setNameEn] = useState(pkg?.nameEn ?? '');
  const [coins, setCoins] = useState(pkg ? String(pkg.coins) : '');
  const [price, setPrice] = useState(pkg ? (pkg.priceCents / 100).toFixed(2) : '');
  const [badge, setBadge] = useState(pkg?.badge ?? '');
  const [sortOrder, setSortOrder] = useState(String(pkg?.sortOrder ?? 0));
  const [isActive, setIsActive] = useState(pkg?.isActive ?? true);

  const coinsNum = Number(coins);
  const priceCents = Math.round(Number(price) * 100);
  const errors: string[] = [];
  if (!nameAr.trim()) errors.push('Arabic name is required.');
  if (!nameEn.trim()) errors.push('English name is required.');
  if (!Number.isInteger(coinsNum) || coinsNum < 1) errors.push('Coins must be a whole number ≥ 1.');
  if (!Number.isFinite(priceCents) || priceCents < 100)
    errors.push(`Price must be at least ${formatMoney(100, currency)}.`);
  if (!Number.isInteger(Number(sortOrder))) errors.push('Order must be a whole number.');

  const submit = (e: React.FormEvent): void => {
    e.preventDefault();
    if (errors.length > 0) {
      toast.error(errors[0]);
      return;
    }
    onSave({
      nameAr: nameAr.trim(),
      nameEn: nameEn.trim(),
      coins: coinsNum,
      priceCents,
      badge: badge.trim() || null,
      sortOrder: Number(sortOrder),
      isActive,
    });
  };

  return (
    <Dialog open onOpenChange={(open) => (open ? undefined : onClose())}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{pkg ? 'Edit package' : 'New coin package'}</DialogTitle>
          <DialogDescription>
            A price change applies to new purchases only; past ones keep what they paid.
          </DialogDescription>
        </DialogHeader>
        <form onSubmit={submit} className="space-y-4">
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-2">
              <Label htmlFor="nameAr">Name (Arabic)</Label>
              <Input
                id="nameAr"
                dir="rtl"
                maxLength={60}
                value={nameAr}
                onChange={(e) => setNameAr(e.target.value)}
                placeholder="باقة البداية"
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="nameEn">Name (English)</Label>
              <Input
                id="nameEn"
                maxLength={60}
                value={nameEn}
                onChange={(e) => setNameEn(e.target.value)}
                placeholder="Starter"
              />
            </div>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-2">
              <Label htmlFor="coins">Coins</Label>
              <Input
                id="coins"
                type="number"
                min={1}
                step={1}
                value={coins}
                onChange={(e) => setCoins(e.target.value)}
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="price">Price ({currency})</Label>
              <Input
                id="price"
                type="number"
                min={1}
                step="0.01"
                value={price}
                onChange={(e) => setPrice(e.target.value)}
              />
            </div>
          </div>
          <div className="grid grid-cols-3 gap-3">
            <div className="col-span-2 space-y-2">
              <Label htmlFor="badge">Badge (optional)</Label>
              <Input
                id="badge"
                dir="auto"
                maxLength={30}
                value={badge}
                onChange={(e) => setBadge(e.target.value)}
                placeholder="الأكثر مبيعاً"
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="order">Order</Label>
              <Input
                id="order"
                type="number"
                step={1}
                value={sortOrder}
                onChange={(e) => setSortOrder(e.target.value)}
              />
            </div>
          </div>
          <div className="space-y-2">
            <Label>Status</Label>
            <Select
              value={isActive ? 'active' : 'hidden'}
              onValueChange={(v) => setIsActive(v === 'active')}
            >
              <SelectTrigger>
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value="active">On sale — shown in the app store</SelectItem>
                <SelectItem value="hidden">Hidden — not for sale</SelectItem>
              </SelectContent>
            </Select>
          </div>
          {coinsNum > 0 && priceCents >= 100 ? (
            <p className="text-xs text-muted-foreground">
              {formatNumber(coinsNum)} coins for {formatMoney(priceCents, currency)} ≈{' '}
              {formatMoney(Math.round(priceCents / coinsNum), currency)} per coin.
            </p>
          ) : null}
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose}>
              Cancel
            </Button>
            <Button type="submit" disabled={saving}>
              {saving ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
              {pkg ? 'Save changes' : 'Create package'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
