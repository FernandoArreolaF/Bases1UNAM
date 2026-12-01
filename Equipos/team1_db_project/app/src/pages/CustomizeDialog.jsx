import { DndContext } from '@dnd-kit/core'
import { restrictToVerticalAxis } from '@dnd-kit/modifiers'
import { SortableContext, arrayMove, useSortable } from '@dnd-kit/sortable'
import { CSS } from '@dnd-kit/utilities'
import { RiDraggable } from '@remixicon/react'
import { Button } from '../components/Button'
import {
  Dialog,
  DialogClose,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '../components/Dialog'
import { Switch } from '../components/Switch'
import { defaultSettings, widgets } from '../widgets'

function WidgetRow({ item, onChange }) {
  const Icon = widgets[item.id].icon
  const { attributes, listeners, setNodeRef, transform, transition } = useSortable({ id: item.id })

  return (
    <li
      ref={setNodeRef}
      style={{ transform: CSS.Translate.toString(transform), transition }}
      className="flex items-center gap-3 rounded-md border border-gray-200 bg-white p-2"
    >
      <button className="cursor-grab touch-none p-1 text-gray-400 hover:text-gray-600" {...attributes} {...listeners}>
        <RiDraggable className="size-5" />
      </button>
      <Switch checked={item.visible} onCheckedChange={(visible) => onChange({ ...item, visible })} />
      <Icon className="size-5 text-indigo-600" />
      <span className="flex-1 text-sm font-medium text-gray-900">{widgets[item.id].title}</span>
    </li>
  )
}

export default function CustomizeDialog({ settings, onChange }) {
  // DND-kit library is used for the drag reordering
  function moveWidget({ active, over }) {
    if (!over || active.id === over.id) return
    const from = settings.findIndex((item) => item.id === active.id)
    const to = settings.findIndex((item) => item.id === over.id)
    onChange(arrayMove(settings, from, to))
  }

  function changeWidget(newItem) {
    onChange(settings.map((item) => (item.id === newItem.id ? newItem : item)))
  }

  return (
    <Dialog>
      <DialogTrigger asChild>
        <Button variant="secondary">Customize</Button>
      </DialogTrigger>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>Customize dashboard</DialogTitle>
          <DialogDescription>Drag to reorder and turn widgets on or off.</DialogDescription>
        </DialogHeader>

        <DndContext onDragEnd={moveWidget} modifiers={[restrictToVerticalAxis]}>
          <SortableContext items={settings}>
            <ul className="mt-6 space-y-2">
              {settings.map((item) => (
                <WidgetRow key={item.id} item={item} onChange={changeWidget} />
              ))}
            </ul>
          </SortableContext>
        </DndContext>

        <DialogFooter className="mt-6">
          <Button variant="secondary" onClick={() => onChange(defaultSettings)}>
            Reset
          </Button>
          <DialogClose asChild>
            <Button>Done</Button>
          </DialogClose>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}
