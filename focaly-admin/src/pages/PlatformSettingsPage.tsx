import { Coins, Gift, Loader2, Settings2, Wrench } from 'lucide-react';
import { useEffect, useState } from 'react';
import { toast } from 'sonner';

import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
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
import { usePlatformSettings, useUpdatePlatformSettings } from '@/hooks/admin';
import { apiErrorMessage } from '@/lib/api';
import { AI_FEATURE_LABELS } from '@/lib/coins';
import { formatDateTime, formatNumber } from '@/lib/utils';
import { AI_FEATURES, type AiFeature, type AiFeatureCosts } from '@/types/api';

export function PlatformSettingsPage(): JSX.Element {
  const { data, isLoading } = usePlatformSettings();
  const updateMut = useUpdatePlatformSettings();

  const [welcomeCoins, setWelcomeCoins] = useState('20');
  const [pointsPerSession, setPointsPerSession] = useState('10');
  const [pointsPerChapter, setPointsPerChapter] = useState('20');
  const [costs, setCosts] = useState<Record<AiFeature, string>>(
    () => Object.fromEntries(AI_FEATURES.map((f) => [f, '0'])) as Record<AiFeature, string>,
  );
  const [aiHourlyLimit, setAiHourlyLimit] = useState('5');
  const [maintenanceMode, setMaintenanceMode] = useState('false');
  const [maintenanceMessage, setMaintenanceMessage] = useState('');
  const [currency, setCurrency] = useState('EGP');

  useEffect(() => {
    if (data) {
      setWelcomeCoins(String(data.welcomeCoins));
      setPointsPerSession(String(data.pointsPerSession ?? 10));
      setPointsPerChapter(String(data.pointsPerChapter ?? 20));
      setCosts(
        Object.fromEntries(
          AI_FEATURES.map((f) => [f, String(data.aiFeatureCosts[f])]),
        ) as Record<AiFeature, string>,
      );
      setAiHourlyLimit(String(data.aiHourlyLimit));
      setMaintenanceMode(String(data.maintenanceMode));
      setMaintenanceMessage(data.maintenanceMessage ?? '');
      setCurrency(data.pricing.currency);
    }
  }, [data]);

  if (isLoading || !data) {
    return <Skeleton className="h-96 w-full" />;
  }

  const onSave = (e: React.FormEvent): void => {
    e.preventDefault();
    const aiFeatureCosts = {} as AiFeatureCosts;
    for (const feature of AI_FEATURES) {
      // An empty box must not silently become 0 (= free).
      const cost = costs[feature].trim() === '' ? NaN : Number(costs[feature]);
      if (!Number.isInteger(cost) || cost < 0) {
        toast.error(`${AI_FEATURE_LABELS[feature].label}: cost must be a whole number ≥ 0`);
        return;
      }
      aiFeatureCosts[feature] = cost;
    }
    const welcome = welcomeCoins.trim() === '' ? NaN : Number(welcomeCoins);
    if (!Number.isInteger(welcome) || welcome < 0) {
      toast.error('Welcome coins must be a whole number ≥ 0');
      return;
    }
    const sessionPts = pointsPerSession.trim() === '' ? NaN : Number(pointsPerSession);
    const chapterPts = pointsPerChapter.trim() === '' ? NaN : Number(pointsPerChapter);
    for (const [label, value] of [
      ['Points per study session', sessionPts],
      ['Points per lesson', chapterPts],
    ] as const) {
      if (!Number.isInteger(value) || value < 0 || value > 10000) {
        toast.error(`${label} must be a whole number between 0 and 10000`);
        return;
      }
    }
    updateMut.mutate(
      {
        welcomeCoins: welcome,
        pointsPerSession: sessionPts,
        pointsPerChapter: chapterPts,
        aiFeatureCosts,
        aiHourlyLimit: Number(aiHourlyLimit),
        maintenanceMode: maintenanceMode === 'true',
        maintenanceMessage,
        // Blank hands the currency back to the env var.
        currency: currency.trim() ? currency.trim().toUpperCase() : null,
      },
      {
        onSuccess: () => toast.success('Platform settings saved'),
        onError: (err) => toast.error(apiErrorMessage(err)),
      },
    );
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="flex items-center gap-2 text-2xl font-bold">
          <Settings2 className="h-6 w-6" /> Platform Settings
        </h1>
        <p className="text-sm text-muted-foreground">
          Coin prices of AI features, the welcome gift, study points, AI rate limits and maintenance mode.
        </p>
      </div>

      <div className="grid gap-4 sm:grid-cols-3">
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="flex items-center gap-2 text-sm text-muted-foreground">
              <Gift className="h-4 w-4" /> Welcome gift
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-semibold">
              {formatNumber(data.welcomeCoins)}
              <span className="text-sm font-normal text-muted-foreground"> coins</span>
            </div>
            <p className="mt-1 text-xs text-muted-foreground">Once per account</p>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="flex items-center gap-2 text-sm text-muted-foreground">
              <Coins className="h-4 w-4" /> Study pack cost
            </CardTitle>
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-semibold">
              {formatNumber(data.aiFeatureCosts.study_pack)}
              <span className="text-sm font-normal text-muted-foreground"> coins</span>
            </div>
            <p className="mt-1 text-xs text-muted-foreground">
              +{formatNumber(data.aiFeatureCosts.audio_surcharge)} when the input is audio
            </p>
          </CardContent>
        </Card>
        <Card>
          <CardHeader className="pb-2">
            <CardTitle className="flex items-center gap-2 text-sm text-muted-foreground">
              <Wrench className="h-4 w-4" /> Maintenance
            </CardTitle>
          </CardHeader>
          <CardContent>
            {data.maintenanceMode ? (
              <Badge variant="destructive">Active</Badge>
            ) : (
              <Badge variant="outline">Off</Badge>
            )}
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Configuration</CardTitle>
          <CardDescription>
            {data.updatedAt ? `Last updated ${formatDateTime(data.updatedAt)}` : 'Using defaults'}
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={onSave} className="space-y-6">
            <div className="space-y-4">
              <div>
                <h3 className="text-sm font-semibold">Coins</h3>
                <p className="text-xs text-muted-foreground">
                  Cost changes apply to the next request; nothing already charged changes. A cost
                  of 0 makes the feature free.
                </p>
              </div>
              <div className="grid gap-4 sm:grid-cols-3">
                <div className="space-y-2">
                  <Label htmlFor="welcomeCoins">Welcome gift (coins)</Label>
                  <Input
                    id="welcomeCoins"
                    type="number"
                    min={0}
                    max={100000}
                    step={1}
                    value={welcomeCoins}
                    onChange={(e) => setWelcomeCoins(e.target.value)}
                  />
                  <p className="text-xs text-muted-foreground">
                    Only for accounts that have not received it yet.
                  </p>
                </div>
                <div className="space-y-2">
                  <Label htmlFor="currency">Payment currency</Label>
                  <Input
                    id="currency"
                    maxLength={3}
                    value={currency}
                    onChange={(e) => setCurrency(e.target.value.toUpperCase())}
                    placeholder="EGP"
                  />
                  <p className="text-xs text-muted-foreground">
                    Used for coin package prices at Paymob.
                  </p>
                </div>
              </div>
              <div className="grid gap-4 sm:grid-cols-3">
                {AI_FEATURES.map((feature) => (
                  <div key={feature} className="space-y-2">
                    <Label htmlFor={`cost-${feature}`}>{AI_FEATURE_LABELS[feature].label}</Label>
                    <Input
                      id={`cost-${feature}`}
                      type="number"
                      min={0}
                      max={10000}
                      step={1}
                      value={costs[feature]}
                      onChange={(e) => setCosts((c) => ({ ...c, [feature]: e.target.value }))}
                    />
                    <p className="text-xs text-muted-foreground">
                      {AI_FEATURE_LABELS[feature].hint}
                    </p>
                  </div>
                ))}
              </div>
            </div>

            <div className="space-y-4">
              <div>
                <h3 className="text-sm font-semibold">Study points</h3>
                <p className="text-xs text-muted-foreground">
                  Points users earn for studying. Each session day and each lesson pays out once;
                  0 turns that reward off.
                </p>
              </div>
              <div className="grid gap-4 sm:grid-cols-3">
                <div className="space-y-2">
                  <Label htmlFor="pointsPerSession">Points per study session</Label>
                  <Input
                    id="pointsPerSession"
                    type="number"
                    min={0}
                    max={10000}
                    step={1}
                    value={pointsPerSession}
                    onChange={(e) => setPointsPerSession(e.target.value)}
                  />
                  <p className="text-xs text-muted-foreground">
                    When a scheduled session is completed.
                  </p>
                </div>
                <div className="space-y-2">
                  <Label htmlFor="pointsPerChapter">Points per lesson / chapter</Label>
                  <Input
                    id="pointsPerChapter"
                    type="number"
                    min={0}
                    max={10000}
                    step={1}
                    value={pointsPerChapter}
                    onChange={(e) => setPointsPerChapter(e.target.value)}
                  />
                  <p className="text-xs text-muted-foreground">
                    The first time a lesson or chapter is ticked off.
                  </p>
                </div>
              </div>
            </div>

            <div className="space-y-4">
              <h3 className="text-sm font-semibold">AI rate limits</h3>
              <p className="text-xs text-muted-foreground">
                Abuse guard only — coins are the real limit on AI use.
              </p>
              <div className="grid gap-4 sm:grid-cols-2">
                <div className="space-y-2">
                  <Label htmlFor="aiHourly">Jobs per hour (per user)</Label>
                  <Input
                    id="aiHourly"
                    type="number"
                    min={1}
                    max={1000}
                    value={aiHourlyLimit}
                    onChange={(e) => setAiHourlyLimit(e.target.value)}
                  />
                </div>
              </div>
            </div>

            <div className="space-y-4">
              <h3 className="text-sm font-semibold">Maintenance mode</h3>
              <div className="grid gap-4 sm:grid-cols-2">
                <div className="space-y-2">
                  <Label>Status</Label>
                  <Select value={maintenanceMode} onValueChange={setMaintenanceMode}>
                    <SelectTrigger>
                      <SelectValue />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="false">Off — app works normally</SelectItem>
                      <SelectItem value="true">On — block users (admins exempt)</SelectItem>
                    </SelectContent>
                  </Select>
                </div>
                <div className="space-y-2 sm:col-span-2">
                  <Label htmlFor="maintenanceMsg">Maintenance message (optional)</Label>
                  <Input
                    id="maintenanceMsg"
                    value={maintenanceMessage}
                    onChange={(e) => setMaintenanceMessage(e.target.value)}
                    placeholder="We are performing scheduled maintenance…"
                  />
                </div>
              </div>
            </div>

            <Button type="submit" disabled={updateMut.isPending}>
              {updateMut.isPending ? <Loader2 className="h-4 w-4 animate-spin" /> : null}
              Save settings
            </Button>
          </form>
        </CardContent>
      </Card>
    </div>
  );
}
