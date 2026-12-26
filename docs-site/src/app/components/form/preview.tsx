'use client'

import { Button } from '@refraction-ui/react-button'
import { Checkbox } from '@refraction-ui/react-checkbox'
import {
  Form,
  FormControl,
  FormDescription,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
  useForm,
} from '@refraction-ui/react-form'
import { Input } from '@refraction-ui/react-input'
import { NativeSelect } from '@refraction-ui/react-native-select'
import { RadioGroup, RadioItem } from '@refraction-ui/react-radio'

/** What the components page shows for Form: a workspace being set up, with one answer still to correct. */
export default function Preview() {
  const form = useForm({
    defaultValues: { name: 'Northwind', address: 'acme', size: '11' },
    errors: { address: { type: 'taken', message: 'acme is taken. Try acme-studio.' } },
  })
  return (
    <Form {...form}>
      <form
        onSubmit={form.handleSubmit(() => {})}
        className="grid w-full gap-4 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-card-foreground @md:p-6"
      >
        <div className="hidden @md:block">
          <p className="text-lg font-semibold leading-6">Create your workspace</p>
          <p className="text-sm text-muted-foreground">You can change all of this later.</p>
        </div>
        <div className="grid gap-4 @md:grid-cols-2">
          <FormField
            control={form.control}
            name="name"
            render={({ field }) => (
              <FormItem className="hidden @md:flex">
                <FormLabel>Workspace name</FormLabel>
                <FormControl>
                  <Input {...field} />
                </FormControl>
                <FormDescription>Everyone you invite sees it.</FormDescription>
              </FormItem>
            )}
          />
          <FormField
            control={form.control}
            name="address"
            render={({ field }) => (
              <FormItem>
                <FormLabel>Web address</FormLabel>
                <FormControl>
                  <Input {...field} />
                </FormControl>
                <FormMessage />
              </FormItem>
            )}
          />
        </div>
        <div className="grid gap-4 @md:grid-cols-2">
          <FormField
            control={form.control}
            name="size"
            render={({ field }) => (
              <FormItem>
                <FormLabel>Team size</FormLabel>
                <FormControl>
                  <NativeSelect containerClassName="w-full" {...field}>
                    <option value="1">1 to 10 people</option>
                    <option value="11">11 to 50 people</option>
                    <option value="51">More than 50</option>
                  </NativeSelect>
                </FormControl>
              </FormItem>
            )}
          />
          <div className="hidden space-y-2.5 text-sm @md:block">
            <p className="font-medium leading-none">Who can join</p>
            <RadioGroup defaultValue="invited" name="form-preview-join">
              <RadioItem value="invited">People you invite</RadioItem>
              <RadioItem value="company">Anyone at your company</RadioItem>
            </RadioGroup>
          </div>
        </div>
        <div className="flex items-center justify-between gap-4 @md:border-t @md:border-border @md:pt-4">
          <label className="hidden items-center gap-2.5 text-sm @md:flex">
            <Checkbox checked onCheckedChange={() => {}} />
            Send me a weekly summary
          </label>
          <Button type="submit" className="w-full @md:w-auto">
            Create workspace
          </Button>
        </div>
      </form>
    </Form>
  )
}
