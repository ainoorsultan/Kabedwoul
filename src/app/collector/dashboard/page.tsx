import { Card, CardHeader, CardTitle, CardContent } from '@/components/ui/card';

export default function CollectorDashboardPage() {
  return (
    <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
      <Card>
        <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
          <CardTitle className="text-sm font-medium">
            Total Earnings
          </CardTitle>
          <span className="text-muted-foreground">₹</span>
        </CardHeader>
        <CardContent>
          <div className="text-2xl font-bold">₹45,231.89</div>
          <p className="text-xs text-muted-foreground">
            +20.1% from last month
          </p>
        </CardContent>
      </Card>
      <Card>
        <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
          <CardTitle className="text-sm font-medium">
            Pickups Today
          </CardTitle>
          <span className="text-muted-foreground">🚚</span>
        </CardHeader>
        <CardContent>
          <div className="text-2xl font-bold">+12</div>
          <p className="text-xs text-muted-foreground">
            2 pending
          </p>
        </CardContent>
      </Card>
      <Card>
        <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
          <CardTitle className="text-sm font-medium">Weight Collected</CardTitle>
          <span className="text-muted-foreground">KG</span>
        </CardHeader>
        <CardContent>
          <div className="text-2xl font-bold">1,234.5 KG</div>
          <p className="text-xs text-muted-foreground">
            +12% from yesterday
          </p>
        </CardContent>
      </Card>
      <Card>
        <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
          <CardTitle className="text-sm font-medium">Active Routes</CardTitle>
          <span className="text-muted-foreground">🗺️</span>
        </CardHeader>
        <CardContent>
          <div className="text-2xl font-bold">+2</div>
          <p className="text-xs text-muted-foreground">
            Covering 5 new areas
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
