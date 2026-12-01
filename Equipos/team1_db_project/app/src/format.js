export function currency(amount) {
  return amount.toLocaleString('es-MX', { style: 'currency', currency: 'MXN' })
}

export function formatDate(text) {
  return new Date(`${text}T00:00`).toLocaleDateString('en-US', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
  })
}

export function toDateText(date) {
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${date.getFullYear()}-${month}-${day}`
}
