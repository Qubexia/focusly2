import { Coins, Loader2, Minus, Plus } from 'lucide-react';
import { useState } from 'react';
import { toast } from 'sonner';

import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';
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
import { Skeleton } from '@/components/ui/skeleton';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import { useAdjustCoins, useCoinWallet } from '@/hooks/admin';
import { apiErrorMessage } from '@/lib/api';
import { AI_FEATURE_LABELS, TRANSACTION_LABELS, formatCoins } from '@/lib/coins';
import { formatDateTime, formatNumber } from '@/lib/utils';
import type { AiFeature, CoinTransaction } from '@/types/api';

const PAGE = 20;

export function CoinWalletCard({ userId }: { userId: string }): JSX.Element {
  const [limit, setLimit] = useState(PAGE);
  const { data: wallet, isLoading } = useCoinWallet(userId, limit);
  const [mode, setMode] = useState<'add' | 'remove' | null>(null);

  return (
    <Card>
      <CardHeader className="flex flex-row flex-wrap items-center justify-between gap-3 space-y-0">
        <CardTitle className="flex items-center gap-2 text-base">
          <Coins className="h-4 w-4" /> Coin wallet
        </CardTitle>
        <div className="flex gap-2">
          <Button size="sm" onClick={() => setMode('add')}>
            <Plus className="h-4 w-4" /> Add coins
          </Button>
          <Button
            size="sm"
            variant="outline"
            disabled={!wallet || wallet.balance === 0}
            onClick={() => setMode('remove')}
          >
            <Minus className="h-4 w-4" /> Remove coins
          </Button>
        </div>
      </CardHeader>
      <CardContent className="space-y-4">
        <div>
          <div className="text-xs text-muted-foreground">Balance</div>
          {isLoading || !wallet ? (
            <Skeleton className="mt-1 h-8 w-24" />
          ) : (
            <div className="text-3xl font-bold">{formatNumber(wallet.balance)}</div>
          )}
        </div>

        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Date</TableHead>
              <TableHead>Type</TableHead>
              <TableHead>Details</TableHead>
              <TableHead className="text-right">Coins</TableHead>
              <TableHead className="text-right">Balance after</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {wallet && wallet.items.length > 0 ? (
              wallet.items.map((t) => (
                <TableRow key={t.id}>
                  <TableCell className="whitespace-nowrap text-sm text-muted-foreground">
                    {formatDateTime(t.createdAt)}
                  </TableCell>
                  <TableCell>
                    <Badge variant={t.amount > 0 ? 'success' : 'secondary'}>
                      {TRANSACTION_LABELS[t.type] ?? t.type}
                    </Badge>
                  </TableCell>
                  <TableCell className="max-w-[320px] truncate text-sm" title={details(t)}>
                    {details(t)}
                  </TableCell>
                  <TableCell
                    className={`text-right font-medium ${t.amount > 0 ? 'text-emerald-600' : ''}`}
                  >
                    {formatCoins(t.amount)}
                  </TableCell>
                  <TableCell className="text-right text-muted-foreground">
                    {t.balanceAfter === null ? '—' : formatNumber(t.balanceAfter)}
                  </TableCell>
                </TableRow>
              ))
            ) : (
              <TableRow>
                <TableCell colSpan={5} className="py-6 text-center text-muted-foreground">
                  {isLoading ? 'Loading…' : 'No coin movements yet.'}
                </TableCell>
              </TableRow>
            )}
          </TableBody>
        </Table>

        {wallet?.nextCursor ? (
          <div className="text-center">
            <Button variant="ghost" size="sm" onClick={() => setLimit((l) => Math.min(l + PAGE, 100))}>
              {limit >= 100 ? 'Showing the latest 100' : 'Show more'}
            </Button>
          </div>
        ) : null}
      </CardContent>

      {mode ? (
        <AdjustDialog
          userId={userId}
          mode={mode}
          balance={wallet?.balance ?? 0}
          onClose={() => setMode(null)}
        />
      ) : null}
    </Card>
  );
}

function details(t: CoinTransaction): string {
  if (t.type === 'spend' && t.feature) {
    return AI_FEATURE_LABELS[t.feature as AiFeature]?.label ?? t.feature;
  }
  // The ledger note for purchases is a raw package id; the payment table below has the detail.
  if (t.type === 'purchase') return 'Coin package (Paymob)';
  return t.note ?? t.refId ?? '—';
}

interface AdjustDialogProps {
  userId: string;
  mode: 'add' | 'remove';
  balance: number;
  onClose: () => void;
}

function AdjustDialog({ userId, mode, balance, onClose }: AdjustDialogProps): JSX.Element {
  const adjust = useAdjustCoins(userId);
  const [amount, setAmount] = useState('');
  const [reason, setReason] = useState('');

  const n = Number(amount);
  const validAmount =
    amount.trim() !== '' && Number.isInteger(n) && n > 0 && (mode === 'add' || n <= balance);

  const submit = (e: React.FormEvent): void => {
    e.preventDefault();
    if (!validAmount) {
      toast.error(
        mode === 'remove' && n > balance
          ? `The user only has ${formatNumber(balance)} coins.`
          : 'Enter a whole number of coins greater than 0.',
      );
      return;
    }
    if (!reason.trim()) {
      toast.error('A reason is required — it is kept in the audit log.');
      return;
    }
    adjust.mutate(
      { amount: mode === 'add' ? n : -n, reason: reason.trim() },
      {
        onSuccess: (r) => {
          toast.success(`Done. New balance: ${formatNumber(r.balance)} coins`);
          onClose();
        },
        onError: (err) => toast.error(apiErrorMessage(err)),
      },
    );
  };

  return (
    <Dialog open onOpenChange={(open) => (open ? undefined : onClose())}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{mode === 'add' ? 'Add coins' : 'Remove coins'}</DialogTitle>
          <DialogDescription>
            Current balance: {formatNumber(balance)} coins.{' '}
            {mode === 'remove' ? 'The balance can never go below zero.' : null}
          </DialogDescription>
        </DialogHeader>
        <form onSubmit={submit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="adjAmount">Coins</Label>
            <Input
              id="adjAmount"
              type="number"
              min={1}
              max={mode === 'remove' ? balance : 1000000}
              step={1}
              autoFocus
              value={amount}
              onChange={(e) => setAmount(e.target.value)}
            />
          </div>
          <div className="space-y-2">
            <Label htmlFor="adjReason">Reason</Label>
            <Input
              id="adjReason"
              dir="auto"
              maxLength={300}
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              placeholder={
                mode === 'add' ? 'Compensation for a failed payment' : 'Refunded outside the app'
              }
            />
          </div>
          {validAmount ? (
            <p className="text-sm text-muted-foreground">
              New balance will be{' '}
              <span className="font-medium text-foreground">
                {formatNumber(mode === 'add' ? balance + n : balance - n)}
              </span>{' '}
              coins.
            </p>
          ) : null}
          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose}>
              Cancel
            </Button>
            <Button
              type="submit"
              variant={mode === 'remove' ? 'destructive' : 'default'}
              disabled={adjust.isPending}
            >
              {adjust.isPending ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
              {mode === 'add' ? 'Add coins' : 'Remove coins'}
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
