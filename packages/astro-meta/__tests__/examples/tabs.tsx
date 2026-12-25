import { Tabs, TabsContent, TabsList, TabsTrigger } from '@refraction-ui/react-tabs'

export const basic = (
  <Tabs defaultValue="overview">
    <TabsList>
      <TabsTrigger value="overview">Overview</TabsTrigger>
      <TabsTrigger value="activity">Activity</TabsTrigger>
      <TabsTrigger value="billing" disabled>
        Billing
      </TabsTrigger>
    </TabsList>
    <TabsContent value="overview">1,204 visits</TabsContent>
    <TabsContent value="activity">3 new comments</TabsContent>
  </Tabs>
)
