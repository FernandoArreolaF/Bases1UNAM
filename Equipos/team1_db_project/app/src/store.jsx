import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import '@fontsource-variable/inter'
import './index.css'
import Store from './pages/Store.jsx'

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <Store />
  </StrictMode>,
)
