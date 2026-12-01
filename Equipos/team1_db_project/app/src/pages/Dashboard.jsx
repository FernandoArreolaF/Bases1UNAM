import { useEffect, useState } from 'react'
import { DateRangePicker } from '../components/DatePicker'
import { supabase } from '../supabase'
import { defaultSettings, widgets } from '../widgets'
import CustomizeDialog from './CustomizeDialog'

// First day of the sample data
const firstRange = { from: new Date(2026, 10, 17), to: new Date() }

// Layout is saved on the browser so that it can persist after revisits
function loadSettings() {
  const saved = localStorage.getItem('dashboard')
  if (!saved) return defaultSettings

  const settings = JSON.parse(saved).filter((item) => widgets[item.id])
  const newWidgets = defaultSettings.filter((item) => !settings.some((s) => s.id === item.id))
  return [...settings, ...newWidgets]
}

export default function Dashboard() {
  const [range, setRange] = useState(firstRange)
  const [settings, setSettings] = useState(loadSettings)
  const [refresh, setRefresh] = useState(0)

  useEffect(() => {
    const channel = supabase
      .channel('ventas')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'venta' }, () => setRefresh((n) => n + 1))
      .subscribe()

    return () => {
      supabase.removeChannel(channel)
    }
  }, [])

  function saveSettings(newSettings) {
    setSettings(newSettings)
    localStorage.setItem('dashboard', JSON.stringify(newSettings))
  }

  return (
    <section>
      <div className="flex items-center justify-between gap-4 border-b border-gray-200 pb-4">
        <DateRangePicker className="w-fit" value={range} onChange={(value) => value && setRange(value)} />
        <CustomizeDialog settings={settings} onChange={saveSettings} />
      </div>

      <div key={refresh} className="mt-6 space-y-8">
        {settings
          .filter((item) => item.visible)
          .map((item) => {
            // Each widget loads its own data based on the selected date in the dashboard
            const Widget = widgets[item.id].component
            const Icon = widgets[item.id].icon
            return (
              <div key={item.id} className="rounded-lg border border-gray-200 p-6">
                <h2 className="flex items-center gap-2 text-lg font-semibold text-gray-900">
                  <Icon className="size-5 text-indigo-600" />
                  {widgets[item.id].title}
                </h2>
                <div className="mt-4">
                  <Widget range={range} />
                </div>
              </div>
            )
          })}
      </div>
    </section>
  )
}
