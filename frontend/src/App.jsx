
import { useEffect, useRef, useState } from 'react'
import { api } from './api.js'

const isStaging = window.location.hostname.includes('-dev.')

const emptyCenter = {
  center_name: '',
  location: '',
  capacity: '',
  status: 'open',
}

const emptyFamily = {
  family_name: '',
  head_of_family: '',
  member_count: '',
  contact_number: '',
}

function today() {
  const date = new Date()
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${year}-${month}-${day}`
}

export default function App() {
  const [user, setUser] = useState(null)
  const previousUser = useRef(null)
  const [showStaffLogin, setShowStaffLogin] = useState(false)
  const [publicCenters, setPublicCenters] = useState([])
  const [publicLoading, setPublicLoading] = useState(true)
  const [publicError, setPublicError] = useState('')
  const [activeSection, setActiveSection] = useState('dashboard')
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(true)
  const [loggingIn, setLoggingIn] = useState(false)

  const [centers, setCenters] = useState([])
  const [families, setFamilies] = useState([])
  const [distributions, setDistributions] = useState([])
  const [dashboardLoading, setDashboardLoading] = useState(false)
  const [dashboardError, setDashboardError] = useState('')

  const [showAddForm, setShowAddForm] = useState(false)
  const [newCenter, setNewCenter] = useState({ ...emptyCenter })
  const [savingCenter, setSavingCenter] = useState(false)
  const [editingCenter, setEditingCenter] = useState(null)
  const [savingEdit, setSavingEdit] = useState(false)
  const [deletingCenterId, setDeletingCenterId] = useState(null)

  const [newFamily, setNewFamily] = useState({ ...emptyFamily })
  const [savingFamily, setSavingFamily] = useState(false)
  const [familyError, setFamilyError] = useState('')
  const [familyMessage, setFamilyMessage] = useState('')

  const [newDistribution, setNewDistribution] = useState({
    family_id: '',
    distribution_type: 'Food Pack',
    quantity: '1',
    distribution_date: today(),
  })
  const [savingDistribution, setSavingDistribution] = useState(false)
  const [reliefError, setReliefError] = useState('')
  const [reliefMessage, setReliefMessage] = useState('')

  const [formError, setFormError] = useState('')
  const [actionMessage, setActionMessage] = useState('')
  const [managers, setManagers] = useState([])
  const [managerForm, setManagerForm] = useState({ id: null, full_name: '', username: '', password: '', center_id: '' })
  const [showManagerPassword, setShowManagerPassword] = useState(false)
  const [showManagerForm, setShowManagerForm] = useState(false)
  const [managerError, setManagerError] = useState('')
  const [managerMessage, setManagerMessage] = useState('')
  const [savingManager, setSavingManager] = useState(false)
  const [selectedCenterId, setSelectedCenterId] = useState('all')
  const [activities, setActivities] = useState([])
  const [activityLoading, setActivityLoading] = useState(false)
  const [activityError, setActivityError] = useState('')
  const [activityFilters, setActivityFilters] = useState({
    center_id: 'all',
    user_id: 'all',
    action: 'all',
    date_from: '',
    date_to: '',
  })

  // Show 10 records by default, with an option to view the full list.
  const [expandedRecords, setExpandedRecords] = useState({})

  function getDisplayedRecords(key, records) {
    return expandedRecords[key] ? records : records.slice(0, 10)
  }

  function renderRecordLimit(key, records) {
    if (records.length <= 10) return null

    const expanded = Boolean(expandedRecords[key])
    const shown = expanded ? records.length : 10

    return (
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '12px', flexWrap: 'wrap', marginTop: '14px' }}>
        <span className="muted">Showing {shown} of {records.length} records</span>
        <button
          type="button"
          className="secondary-button"
          onClick={() => setExpandedRecords((current) => ({ ...current, [key]: !current[key] }))}
        >
          {expanded ? 'Show first 10' : `Show all ${records.length}`}
        </button>
      </div>
    )
  }

  // Check existing login session
  useEffect(() => {
    async function checkSession() {
      try {
        const data = await api.get('auth.php')
        setUser(data.user)
      } catch {
        setUser(null)
      } finally {
        setLoading(false)
      }
    }

    checkSession()
  }, [])

  useEffect(() => {
    if (previousUser.current && !user && !loading) {
      window.history.replaceState(
        null,
        '',
        window.location.pathname + window.location.search
      )

      window.scrollTo({ top: 0, behavior: 'instant' })
    }

    previousUser.current = user
  }, [user, loading])

// Load public evacuation center information
useEffect(() => {
  if (loading || user || showStaffLogin) return

  loadPublicCenters()
}, [loading, user, showStaffLogin])


  // Load dashboard data after login
  useEffect(() => {
    if (!user) return

    loadDashboardData()
    if (user.role === 'admin') loadManagers()
  }, [user])

  // Load Admin activity history whenever its filters change.
  useEffect(() => {
    if (user?.role === 'admin') loadActivities()
  }, [user, activityFilters])

  async function loadDashboardData() {
    setDashboardLoading(true)
    setDashboardError('')

    try {
      const [centerData, familyData, reliefData] = await Promise.all([
        api.get('centers.php'),
        api.get('families.php'),
        api.get('relief.php'),
      ])

      setCenters(centerData.centers)
      setFamilies(familyData.families)
      setDistributions(reliefData.distributions)
    } catch (e) {
      setDashboardError(e.message)
    } finally {
      setDashboardLoading(false)
    }
  }

  async function loadPublicCenters() {
  setPublicLoading(true)
  setPublicError('')

  try {
    const data = await api.get('centers.php')
    setPublicCenters(data.centers || [])
  } catch (e) {
    setPublicError(e.message)
  } finally {
    setPublicLoading(false)
  }
}

  async function refreshCenters() {
    const data = await api.get('centers.php')
    setCenters(data.centers)
  }

  async function refreshFamilies() {
    const data = await api.get('families.php')
    setFamilies(data.families)
  }

  async function refreshRelief() {
    const data = await api.get('relief.php')
    setDistributions(data.distributions)
  }

  async function loadManagers() {
    const data = await api.get('users.php')
    setManagers(data.managers || [])
  }

  async function loadActivities() {
    setActivityLoading(true)
    setActivityError('')

    try {
      const params = new URLSearchParams()
      Object.entries(activityFilters).forEach(([key, value]) => {
        if (value && value !== 'all') params.set(key, value)
      })

      const query = params.toString()
      const data = await api.get(`activity.php${query ? `?${query}` : ''}`)
      setActivities(data.activities || [])
    } catch (e) {
      setActivityError(e.message)
    } finally {
      setActivityLoading(false)
    }
  }

  async function handleSaveManager(e) {
    e.preventDefault()
    setManagerError('')
    setManagerMessage('')
    setSavingManager(true)
    try {
      const payload = { ...managerForm, center_id: Number(managerForm.center_id) }
      if (managerForm.id) await api.put('users.php', payload)
      else await api.post('users.php', payload)
      await loadManagers()
      setManagerForm({ id: null, full_name: '', username: '', password: '', center_id: '' })
      setShowManagerForm(false)
      setManagerMessage(managerForm.id ? 'Camp Manager account updated.' : 'Camp Manager account created.')
    } catch (e) { setManagerError(e.message) }
    finally { setSavingManager(false) }
  }

  function startEditManager(manager) {
    setManagerForm({ id: manager.id, full_name: manager.full_name || '', username: manager.username || '', password: '', center_id: String(manager.center_id ?? '') })
    setShowManagerForm(true)
    setManagerError('')
    setManagerMessage('')
  }

  async function handleDeleteManager(manager) {
    if (!window.confirm(`Delete the account for ${manager.full_name}? Historical records will be kept.`)) return
    setManagerError('')
    setManagerMessage('')
    try {
      await api.del('users.php', { id: manager.id })
      await loadManagers()
      setManagerMessage('Camp Manager account deleted. Historical records were preserved.')
    } catch (e) { setManagerError(e.message) }
  }

  // Navigate to a dashboard section
  function navigateToSection(section) {
    setActiveSection(section)

    document.getElementById(section)?.scrollIntoView({
      behavior: 'smooth',
      block: 'start',
    })
  }

  // Handle login
  async function handleLogin(e) {
    e.preventDefault()
    setError('')
    setLoggingIn(true)

    try {
      const data = await api.post('auth.php', { username, password })
      setUser(data.user)
      setPassword('')
      setActiveSection('dashboard')
    } catch (e) {
      setError(e.message)
    } finally {
      setLoggingIn(false)
    }
  }


// Handle logout
async function handleLogout() {
  try {
    await api.del('auth.php')
    setUser(null)
    setShowStaffLogin(false)
    setCenters([])
    setFamilies([])
    setDistributions([])
    setUsername('')
    setPassword('')
    setError('')
    setDashboardError('')
    setActiveSection('dashboard')

    // Clear the previous section link and return to the top
    window.history.replaceState(
      null,
      '',
      window.location.pathname + window.location.search
    )

  } catch (e) {
    setError(e.message)
  }
}


  // Add an evacuation center
  async function handleAddCenter(e) {
    e.preventDefault()
    setFormError('')
    setActionMessage('')
    setSavingCenter(true)

    try {
      await api.post('centers.php', {
        ...newCenter,
        capacity: Number(newCenter.capacity),
      })

      await refreshCenters()
      setNewCenter({ ...emptyCenter })
      setShowAddForm(false)
      setActionMessage('Evacuation center added successfully.')
    } catch (e) {
      setFormError(e.message)
    } finally {
      setSavingCenter(false)
    }
  }

  // Open center edit form
  function startEditCenter(center) {
    setEditingCenter({
      id: center.id,
      center_name: center.center_name,
      location: center.location,
      capacity: String(center.capacity),
      status: center.status,
    })

    setShowAddForm(false)
    setFormError('')
    setActionMessage('')
  }

  // Update an evacuation center
  async function handleEditCenter(e) {
    e.preventDefault()
    setFormError('')
    setSavingEdit(true)

    try {
      await api.put('centers.php', {
        ...editingCenter,
        capacity: Number(editingCenter.capacity),
      })

      await refreshCenters()
      setEditingCenter(null)
      setActionMessage('Evacuation center updated successfully.')
    } catch (e) {
      setFormError(e.message)
    } finally {
      setSavingEdit(false)
    }
  }

  // Delete an evacuation center
  async function handleDeleteCenter(center) {
    if (!window.confirm(`Delete "${center.center_name}"?`)) return

    setFormError('')
    setActionMessage('')
    setDeletingCenterId(center.id)

    try {
      await api.del('centers.php', { id: center.id })
      await refreshCenters()
      setActionMessage('Evacuation center deleted successfully.')
    } catch (e) {
      setFormError(e.message)
    } finally {
      setDeletingCenterId(null)
    }
  }

  // Register and check in a family
  async function handleAddFamily(e) {
    e.preventDefault()
    setFamilyError('')
    setFamilyMessage('')
    setSavingFamily(true)

    try {
      await api.post('families.php', {
        ...newFamily,
        member_count: Number(newFamily.member_count),
        center_id: Number(user.center_id),
      })

      await Promise.all([refreshFamilies(), refreshCenters()])

      setNewFamily({ ...emptyFamily })
      setFamilyMessage('Family checked in successfully.')
    } catch (e) {
      setFamilyError(e.message)
    } finally {
      setSavingFamily(false)
    }
  }

  // Check out a family
  async function handleCheckOut(family) {
    if (!window.confirm(`Check out ${family.family_name}?`)) return

    setFamilyError('')
    setFamilyMessage('')

    try {
      await api.put('families.php', { id: family.id })
      await Promise.all([refreshFamilies(), refreshCenters()])
      setFamilyMessage(`${family.family_name} checked out successfully.`)
    } catch (e) {
      setFamilyError(e.message)
    }
  }

  // Record a relief distribution
  async function handleAddDistribution(e) {
    e.preventDefault()
    setReliefError('')
    setReliefMessage('')
    setSavingDistribution(true)

    try {
      await api.post('relief.php', {
        ...newDistribution,
        family_id: Number(newDistribution.family_id),
        center_id: Number(user.center_id),
        quantity: Number(newDistribution.quantity),
      })

      await refreshRelief()

      setNewDistribution({
        family_id: '',
        distribution_type: 'Food Pack',
        quantity: '1',
        distribution_date: today(),
      })

      setReliefMessage('Relief distribution recorded successfully.')
    } catch (e) {
      setReliefError(e.message)
    } finally {
      setSavingDistribution(false)
    }
  }

  if (loading) {
    return <main className="login-page">Loading EvacTrack...</main>
  }

  // Public Portal
  if (!user && !showStaffLogin) {
    return (
      <main className="public-page">
        {isStaging && (
          <div className="staging">
            STAGING: Development version
          </div>
        )}

        <header className="public-header">
          <div className="public-brand">
            <img src="/images/evactrack-logo.png" alt="EvacTrack Logo" />
            <span>EvacTrack</span>
          </div>

          <button
            className="public-login-button"
            onClick={() => setShowStaffLogin(true)}
          >
            Staff Login
          </button>
        </header>

        <section className="public-hero">
          <span className="public-eyebrow">STA. LUMINA EMERGENCY RESPONSE</span>
          <h1>Find a Safe Place.</h1>
          <p>
            Check evacuation center availability and find a place
            where your family can stay safe.
          </p>

          <div className="public-summary">
            <div>
              <strong>{publicCenters.length}</strong>
              <span>Total Centers</span>
            </div>

            <div>
              <strong>
                {publicCenters.filter(center => center.status === 'open').length}
              </strong>
              <span>Open Centers</span>
            </div>

            <div>
              <strong>
                {publicCenters.reduce(
                  (total, center) =>
                    total + Number(center.available_capacity || 0),
                  0
                )}
              </strong>
              <span>Available Spaces</span>
            </div>
          </div>
        </section>

        <section className="public-centers">
          <div className="public-section-heading">
            <div>
              <span className="public-eyebrow">EVACUATION INFORMATION</span>
              <h2>Available Evacuation Centers</h2>
              <p>View the current status and available capacity of each center.</p>
            </div>

            <button
              className="public-refresh-button"
              onClick={loadPublicCenters}
              disabled={publicLoading}
            >
              {publicLoading ? 'Refreshing...' : '↻ Refresh'}
            </button>
          </div>

          {publicLoading && (
            <p className="public-message">Loading evacuation centers...</p>
          )}

          {publicError && (
            <div className="public-error">
              {publicError}
              <button onClick={loadPublicCenters}>Try Again</button>
            </div>
          )}

          {!publicLoading && !publicError && (
            <>
            <div className="public-center-grid">
              {getDisplayedRecords('publicCenters', publicCenters).map(center => {
                const occupancy = Number(center.current_occupancy || 0)
                const capacity = Number(center.capacity || 0)
                const available = Number(center.available_capacity || 0)
                const isOpen = center.status === 'open'

                return (
                  <article className="public-center-card" key={center.id}>
                    <div className="public-card-top">
                      <span className="public-center-icon">⌂</span>
                      <span className={`status ${center.status}`}>
                        {center.status}
                      </span>
                    </div>

                    <h3>{center.center_name}</h3>
                    <p className="public-center-location">{center.location}</p>

                    <div className="public-capacity">
                      <div>
                        <span>Current Occupancy</span>
                        <strong>{occupancy} / {capacity}</strong>
                      </div>

                      <div>
                        <span>Available Spaces</span>
                        <strong>{available}</strong>
                      </div>
                    </div>

                    <div className="public-capacity-track">
                      <div
                        style={{
                          width: `${capacity > 0
                            ? Math.min((occupancy / capacity) * 100, 100)
                            : 0}%`
                        }}
                      />
                    </div>

                    <p className="public-availability">
                      {isOpen
                        ? available > 0
                          ? `${available} spaces available`
                          : 'Currently at capacity'
                        : 'Not currently accepting evacuees'}
                    </p>
                  </article>
                )
              })}

              {publicCenters.length === 0 && (
                <p className="public-message">
                  No evacuation centers are currently listed.
                </p>
              )}
            </div>
            {renderRecordLimit('publicCenters', publicCenters)}
            </>
          )}
        </section>

        <section className="public-evacuation-guide">
          <div className="public-guide-heading">
            <span className="public-eyebrow">FAMILY SAFETY GUIDE</span>
            <h2>When You Need to Evacuate</h2>
            <p>Follow these steps to help your family evacuate safely.</p>
          </div>

          <div className="public-guide-grid">
            <article className="public-guide-card">
              <span className="public-guide-number">01</span>
              <h3>Stay informed</h3>
              <p>Listen to official announcements and follow evacuation instructions from your barangay and MDRRMO.</p>
            </article>

            <article className="public-guide-card">
              <span className="public-guide-number">02</span>
              <h3>Prepare essentials</h3>
              <p>Bring drinking water, ready-to-eat food, medicines, identification, important documents, clothes, and basic hygiene items when possible.</p>
            </article>

            <article className="public-guide-card">
              <span className="public-guide-number">03</span>
              <h3>Proceed to safety</h3>
              <p>Go to the evacuation center designated by local authorities. Do not enter closed centers or travel through unsafe routes.</p>
            </article>

            <article className="public-guide-card">
              <span className="public-guide-number">04</span>
              <h3>Register on arrival</h3>
              <p>Approach the Camp Manager or assigned staff. They will record your household and check your family in through EvacTrack.</p>
            </article>

            <article className="public-guide-card">
              <span className="public-guide-number">05</span>
              <h3>Wait for clearance</h3>
              <p>Remain in the designated safe area and do not return home until local authorities announce that it is safe.</p>
            </article>
          </div>

          <div className="public-guide-alert">
            <span className="public-alert-icon">!</span>
            <div>
              <strong>Important reminder</strong>
              <p>Center availability can change quickly. This portal provides occupancy information only. It does not reserve a space or replace official evacuation instructions. For urgent help, contact your barangay or local emergency authorities.</p>
            </div>
          </div>
        </section>

        <footer className="public-footer">
          <span>© 2026 EvacTrack</span>
          <span>Prepared. Protected. Connected.</span>
        </footer>
      </main>
    )
  }

  // Login screen
  if (!user && showStaffLogin) {
    return (
      <main className="login-page">
        {isStaging && (
          <div className="staging">
            STAGING: Development version
          </div>
        )}

        <section className="login-layout">
          <div className="login-visual">
            <div className="login-background-overlay"></div>

        <div className="login-brand">
          <img src="/images/evactrack-logo.png" alt="EvacTrack Logo" />
        </div>

            <div className="visual-content">
              <span className="visual-tag">
                EMERGENCY MANAGEMENT
              </span>

              <h2>
                Stronger Together.
                <br />
                Safer Communities.
              </h2>

              <p>
                Keeping families safe and communities prepared.
              </p>
            </div>

            <div className="login-visual-footer">
              <span className="footer-indicator"></span>
              Prepared. Protected. Connected.
              <span>© 2026 EvacTrack</span>
            </div>
          </div>

          <div className="login-panel">
            <div className="login-panel-content">
              <div className="login-mobile-brand">
                <img
                  src="/images/evactrack-logo.png"
                  alt="EvacTrack Logo"
                />
                <span>EvacTrack</span>
              </div>

              <button
                type="button"
                className="back-public-button"
                onClick={() => {
                  setShowStaffLogin(false)
                  setError('')
                }}
              >
                ← Back to Public Portal
              </button>

              <div className="login-heading">
                <span className="login-eyebrow">
                  SECURE ACCESS
                </span>

                <h2>Welcome back!</h2>

                <p>Sign in to continue to your dashboard.</p>
              </div>

              <form onSubmit={handleLogin}>
                <label htmlFor="username">Username</label>
                <input
                  id="username"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  placeholder="Enter your username"
                  autoComplete="username"
                  required
                />

                <label htmlFor="password">Password</label>
                <input
                  id="password"
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Enter your password"
                  autoComplete="current-password"
                  required
                />

                <label className="show-password-option">
                  <input
                    type="checkbox"
                    checked={showPassword}
                    onChange={(e) => setShowPassword(e.target.checked)}
                  />
                  Show password
                </label>

                {error && <p className="error">{error}</p>}

                <button type="submit" disabled={loggingIn}>
                  <span className="sign-in-label">{loggingIn ? 'Signing in...' : 'Sign In'}</span>
                  {!loggingIn && <span className="sign-in-arrow">→</span>}
                </button>
              </form>

              <div className="login-security">
                <span>◆</span>
                Authorized personnel only
              </div>

              <div className="demo-accounts">
                <h3>Demo Accounts</h3>
                <button type="button" className="demo-account-option" onClick={() => { setUsername('admin'); setPassword('admin123'); setError('') }}>
                  <strong>Administrator:</strong> admin / admin123 <span>Use account ↗</span>
                </button>
                <button type="button" className="demo-account-option" onClick={() => { setUsername('manager'); setPassword('manager123'); setError('') }}>
                  <strong>Camp Manager:</strong> manager / manager123 <span>Use account ↗</span>
                </button>
              </div>
            </div>

            <div className="login-panel-footer">
              EvacTrack · Emergency Management System
            </div>
          </div>
        </section>
      </main>
    )
  }


  const isAdmin = user.role === 'admin'
  const activityManagers = activityFilters.center_id === 'all'
    ? managers
    : managers.filter((manager) => Number(manager.center_id) === Number(activityFilters.center_id))

  const visibleCenters = isAdmin
    ? centers
    : centers.filter(
        (center) => Number(center.id) === Number(user.center_id)
      )

  const centerFilteredFamilies = isAdmin && selectedCenterId !== 'all'
    ? families.filter((family) => Number(family.center_id) === Number(selectedCenterId))
    : families
  const centerFilteredDistributions = isAdmin && selectedCenterId !== 'all'
    ? distributions.filter((item) => Number(item.center_id) === Number(selectedCenterId))
    : distributions
  const visibleFamilies = centerFilteredFamilies
  const visibleDistributions = centerFilteredDistributions

  const activeFamilies = visibleFamilies.filter(
    (family) => family.status === 'checked_in'
  )

  const totalOccupancy = visibleCenters.reduce(
    (total, center) => total + Number(center.current_occupancy),
    0
  )

  const openCenters = visibleCenters.filter(
    (center) => center.status === 'open'
  ).length

  const closedCenters = visibleCenters.filter(
    (center) => center.status === 'closed'
  ).length

  const familyNames = Object.fromEntries(
    families.map((family) => [family.id, family.family_name])
  )

  return (
    <div className="dashboard-layout">
      <aside className="sidebar">
      <div className="sidebar-brand">
        <img src="/images/evactrack-logo.png" alt="EvacTrack Logo" />
      </div>

        <div className="sidebar-label">MAIN MENU</div>

        <nav className="sidebar-nav">
          <a
            href="#dashboard"
            className={activeSection === 'dashboard' ? 'active' : ''}
            onClick={(e) => {
              e.preventDefault()
              navigateToSection('dashboard')
            }}
          >
            <span>▦</span> Dashboard
          </a>

          <a
            href="#centers"
            className={activeSection === 'centers' ? 'active' : ''}
            onClick={(e) => {
              e.preventDefault()
              navigateToSection('centers')
            }}
          >
            <span>⌂</span> Evacuation Centers
          </a>

          <a
            href="#families"
            className={activeSection === 'families' ? 'active' : ''}
            onClick={(e) => {
              e.preventDefault()
              navigateToSection('families')
            }}
          >
            <span>♧</span> Family Records
          </a>

          <a
            href="#relief"
            className={activeSection === 'relief' ? 'active' : ''}
            onClick={(e) => {
              e.preventDefault()
              navigateToSection('relief')
            }}
          >
            <span>▤</span> Relief Distributions
          </a>
          {isAdmin && (
            <a href="#managers" className={activeSection === 'managers' ? 'active' : ''} onClick={(e) => { e.preventDefault(); navigateToSection('managers') }}>
              <span>♙</span> Camp Managers
            </a>
          )}
          {isAdmin && (
            <a href="#activity" className={activeSection === 'activity' ? 'active' : ''} onClick={(e) => { e.preventDefault(); navigateToSection('activity') }}>
              <span>◷</span> Activity History
            </a>
          )}
        </nav>

      <div className="sidebar-footer">
        <div className="sidebar-user">
          <div className="user-avatar">
            {(user.full_name || user.username).charAt(0).toUpperCase()}
          </div>
          <div>
            <strong>{user.full_name || user.username}</strong>
            <small>
              {isAdmin ? 'Administrator' : 'Camp Manager'}
            </small>
          </div>
        </div>

        <button onClick={handleLogout}>Log Out</button>
      </div>
      </aside>

      <main className="app-page">
        {isStaging && (
          <div className="staging">
            STAGING: Development version
          </div>
        )}

        <header className="dashboard-header">
          <div>
            <h1>EvacTrack</h1>
            <p>
              Welcome, {user.full_name || user.username}!
              {' '}| {isAdmin ? 'Administrator' : 'Camp Manager'}
            </p>
          </div>
        </header>

        {dashboardLoading && <p>Loading dashboard data...</p>}
        {dashboardError && <p className="error">{dashboardError}</p>}

        {!dashboardLoading && !dashboardError && (
          <>
            {/* Dashboard overview */}
            <section className="dashboard-section" id="dashboard">
              <h2>Dashboard Overview</h2>
              <p className="muted">
                Monitor evacuation centers and their current occupancy.
              </p>

              <div className="dashboard-cards">
                <article className="stat-card">
                  <span>Total Centers</span>
                  <strong>{visibleCenters.length}</strong>
                </article>

                <article className="stat-card">
                  <span>Open Centers</span>
                  <strong>{openCenters}</strong>
                </article>

                <article className="stat-card">
                  <span>Closed Centers</span>
                  <strong>{closedCenters}</strong>
                </article>

                <article className="stat-card">
                  <span>Current Occupancy</span>
                  <strong>{totalOccupancy}</strong>
                </article>
              </div>
            </section>

            {/* Evacuation center management */}
            <section
              className="center-list management-section"
              id="centers"
            >
              <div className="section-header">
                <h2>Evacuation Centers</h2>

                {isAdmin && (
                  <button
                    onClick={() => {
                      setShowAddForm(!showAddForm)
                      setEditingCenter(null)
                      setFormError('')
                    }}
                  >
                    {showAddForm ? 'Close Form' : 'Add Center'}
                  </button>
                )}
              </div>

              {actionMessage && (
                <p className="success-message">{actionMessage}</p>
              )}

              {formError && !showAddForm && !editingCenter && (
                <p className="error">{formError}</p>
              )}

              {showAddForm && (
                <form className="center-form" onSubmit={handleAddCenter}>
                  <h3>Add Evacuation Center</h3>

                  <label>Center Name</label>
                  <input
                    value={newCenter.center_name}
                    onChange={(e) => setNewCenter({
                      ...newCenter,
                      center_name: e.target.value,
                    })}
                    required
                  />

                  <label>Location</label>
                  <input
                    value={newCenter.location}
                    onChange={(e) => setNewCenter({
                      ...newCenter,
                      location: e.target.value,
                    })}
                    required
                  />

                  <label>Capacity</label>
                  <input
                    type="number"
                    min="1"
                    value={newCenter.capacity}
                    onChange={(e) => setNewCenter({
                      ...newCenter,
                      capacity: e.target.value,
                    })}
                    required
                  />

                  <label>Status</label>
                  <select
                    value={newCenter.status}
                    onChange={(e) => setNewCenter({
                      ...newCenter,
                      status: e.target.value,
                    })}
                  >
                    <option value="open">Open</option>
                    <option value="closed">Closed</option>
                  </select>

                  {formError && <p className="error">{formError}</p>}

                  <div className="form-actions">
                    <button disabled={savingCenter}>
                      {savingCenter ? 'Saving...' : 'Save Center'}
                    </button>
                    <button
                      type="button"
                      className="secondary-button"
                      onClick={() => {
                        setShowAddForm(false)
                        setFormError('')
                      }}
                    >
                      Cancel
                    </button>
                  </div>
                </form>
              )}

              {editingCenter && (
                <form className="center-form" onSubmit={handleEditCenter}>
                  <h3>Edit Evacuation Center</h3>

                  <label>Center Name</label>
                  <input
                    value={editingCenter.center_name}
                    onChange={(e) => setEditingCenter({
                      ...editingCenter,
                      center_name: e.target.value,
                    })}
                    required
                  />

                  <label>Location</label>
                  <input
                    value={editingCenter.location}
                    onChange={(e) => setEditingCenter({
                      ...editingCenter,
                      location: e.target.value,
                    })}
                    required
                  />

                  <label>Capacity</label>
                  <input
                    type="number"
                    min="1"
                    value={editingCenter.capacity}
                    onChange={(e) => setEditingCenter({
                      ...editingCenter,
                      capacity: e.target.value,
                    })}
                    required
                  />

                  <label>Status</label>
                  <select
                    value={editingCenter.status}
                    onChange={(e) => setEditingCenter({
                      ...editingCenter,
                      status: e.target.value,
                    })}
                  >
                    <option value="open">Open</option>
                    <option value="closed">Closed</option>
                  </select>

                  {formError && <p className="error">{formError}</p>}

                  <div className="form-actions">
                    <button disabled={savingEdit}>
                      {savingEdit ? 'Updating...' : 'Update Center'}
                    </button>
                    <button
                      type="button"
                      className="secondary-button"
                      onClick={() => {
                        setEditingCenter(null)
                        setFormError('')
                      }}
                    >
                      Cancel
                    </button>
                  </div>
                </form>
              )}

              <div className="table-wrapper">
                <table>
                  <thead>
                    <tr>
                      <th>Center Name</th>
                      <th>Location</th>
                      <th>Occupancy</th>
                      <th>Available</th>
                      <th>Status</th>
                      {isAdmin && <th>Actions</th>}
                    </tr>
                  </thead>
                  <tbody>
                    {getDisplayedRecords('centers', visibleCenters).map((center) => (
                      <tr key={center.id}>
                        <td>{center.center_name}</td>
                        <td>{center.location}</td>
                        <td>
                          {center.current_occupancy} / {center.capacity}
                        </td>
                        <td>{center.available_capacity}</td>
                        <td>
                          <span className={`status ${center.status}`}>
                            {center.status}
                          </span>
                        </td>
                        {isAdmin && (
                          <td>
                            <div className="center-actions">
                              <button
                                className="edit-button"
                                onClick={() => startEditCenter(center)}
                              >
                                Edit
                              </button>
                              <button
                                className="delete-button"
                                disabled={deletingCenterId === center.id}
                                onClick={() => handleDeleteCenter(center)}
                              >
                                {deletingCenterId === center.id
                                  ? 'Deleting...'
                                  : 'Delete'}
                              </button>
                            </div>
                          </td>
                        )}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
              {renderRecordLimit('centers', visibleCenters)}
            </section>

            {isAdmin && (
              <section className="center-list management-section" id="managers">
                <div className="section-header">
                  <div><h2>Camp Manager Accounts</h2><p className="muted">Create accounts and assign one evacuation center to each manager.</p></div>
                  <button onClick={() => { setShowManagerForm(!showManagerForm); setManagerForm({ id: null, full_name: '', username: '', password: '', center_id: '' }); setManagerError('') }}>{showManagerForm ? 'Close Form' : 'Add Manager'}</button>
                </div>
                {managerMessage && <p className="success-message">{managerMessage}</p>}
                {managerError && <p className="error">{managerError}</p>}
                {showManagerForm && (
                  <form className="center-form" onSubmit={handleSaveManager}>
                    <h3>{managerForm.id ? 'Edit Camp Manager' : 'Create Camp Manager Account'}</h3>
                    <label>Full Name</label>
                    <input value={managerForm.full_name} onChange={(e) => setManagerForm({ ...managerForm, full_name: e.target.value })} maxLength="100" required />
                    <label>Username</label>
                    <input value={managerForm.username} onChange={(e) => setManagerForm({ ...managerForm, username: e.target.value })} maxLength="50" required />
                    <label>{managerForm.id ? 'New Password (optional)' : 'Temporary Password'}</label>
                    <input type={showManagerPassword ? 'text' : 'password'} value={managerForm.password} onChange={(e) => setManagerForm({ ...managerForm, password: e.target.value })} minLength="8" placeholder={managerForm.id ? 'Leave blank to keep current password' : 'At least 8 characters'} required={!managerForm.id} />
                    <label className="show-password-option">
                      <input
                        type="checkbox"
                        checked={showManagerPassword}
                        onChange={(e) => setShowManagerPassword(e.target.checked)}
                      />
                      Show password
                    </label>
                    <label>Assigned Evacuation Center</label>
                    <select value={managerForm.center_id} onChange={(e) => setManagerForm({ ...managerForm, center_id: e.target.value })} required>
                      <option value="">Select one center</option>
                      {centers.map((center) => <option key={center.id} value={center.id}>{center.center_name}</option>)}
                    </select>
                    <div className="form-actions">
                      <button disabled={savingManager}>{savingManager ? 'Saving...' : managerForm.id ? 'Update Account' : 'Create Account'}</button>
                      <button type="button" className="secondary-button" onClick={() => setShowManagerForm(false)}>Cancel</button>
                    </div>
                  </form>
                )}
                <div className="table-wrapper"><table><thead><tr><th>Full Name</th><th>Username</th><th>Assigned Center</th><th>Actions</th></tr></thead><tbody>
                  {getDisplayedRecords('managers', managers).map((manager) => <tr key={manager.id}><td>{manager.full_name || 'Name not provided'}</td><td>{manager.username}</td><td>{manager.center_name || 'No center assigned'}</td><td><div className="center-actions"><button className="edit-button" onClick={() => startEditManager(manager)}>Edit</button><button className="delete-button" onClick={() => handleDeleteManager(manager)}>Delete</button></div></td></tr>)}
                  {managers.length === 0 && <tr><td colSpan="4">No Camp Manager accounts found.</td></tr>}
                </tbody></table></div>
                {renderRecordLimit('managers', managers)}
              </section>
            )}

            {isAdmin && (
              <section className="center-list management-section" id="activity">
                <div className="section-header">
                  <div>
                    <h2>Activity History</h2>
                    <p className="muted">Review actions performed by Camp Managers across all evacuation centers.</p>
                  </div>
                  <button onClick={loadActivities} disabled={activityLoading}>
                    {activityLoading ? 'Refreshing...' : '↻ Refresh'}
                  </button>
                </div>

                <div className="activity-filters">
                  <label>
                    Evacuation Center
                    <select className="activity-filter" value={activityFilters.center_id} onChange={(e) => setActivityFilters({ ...activityFilters, center_id: e.target.value, user_id: 'all' })}>
                      <option value="all">All Centers</option>
                      {centers.map((center) => <option key={center.id} value={center.id}>{center.center_name}</option>)}
                    </select>
                  </label>
                  <label>
                    Camp Manager
                    <select className="activity-filter" value={activityFilters.user_id} onChange={(e) => setActivityFilters({ ...activityFilters, user_id: e.target.value })}>
                      <option value="all">All Managers</option>
                      {activityManagers.map((manager) => <option key={manager.id} value={manager.id}>{manager.full_name || manager.username}</option>)}
                      {activityManagers.length === 0 && <option disabled value="">No managers assigned</option>}
                    </select>
                  </label>
                  <label>
                    Activity Type
                    <select className="activity-filter" value={activityFilters.action} onChange={(e) => setActivityFilters({ ...activityFilters, action: e.target.value })}>
                      <option value="all">All Activities</option>
                      <option value="family_registered">Family Registered</option>
                      <option value="family_checked_in">Family Checked In</option>
                      <option value="family_checked_out">Family Checked Out</option>
                      <option value="relief_distributed">Relief Distributed</option>
                    </select>
                  </label>
                  <label>
                    From
                    <input type="date" value={activityFilters.date_from} onChange={(e) => setActivityFilters({ ...activityFilters, date_from: e.target.value })} />
                  </label>
                  <label>
                    To
                    <input type="date" value={activityFilters.date_to} onChange={(e) => setActivityFilters({ ...activityFilters, date_to: e.target.value })} />
                  </label>
                  <button type="button" className="secondary-button" onClick={() => setActivityFilters({ center_id: 'all', user_id: 'all', action: 'all', date_from: '', date_to: '' })}>
                    Clear Filters
                  </button>
                </div>

                {activityError && <p className="error">{activityError}</p>}
                {activityLoading && <p className="muted">Loading activity history...</p>}

                {!activityLoading && !activityError && (
                  <div className="table-wrapper">
                    <table>
                      <thead>
                        <tr>
                          <th>Date &amp; Time</th>
                          <th>Activity</th>
                          <th>Performed By</th>
                          <th>Center</th>
                          <th>Family</th>
                          <th>Details</th>
                        </tr>
                      </thead>
                      <tbody>
                        {getDisplayedRecords('activities', activities).map((item) => (
                          <tr key={item.id}>
                            <td>{new Date(String(item.created_at).replace(' ', 'T')).toLocaleString()}</td>
                            <td>{({
                              family_registered: 'Family Registered',
                              family_checked_in: 'Family Checked In',
                              family_checked_out: 'Family Checked Out',
                              relief_distributed: 'Relief Distributed',
                            })[item.action] || item.action}</td>
                            <td>{item.username}</td>
                            <td>{item.center_name}</td>
                            <td>{item.family_name || '—'}</td>
                            <td>{item.description}</td>
                          </tr>
                        ))}
                        {activities.length === 0 && (
                          <tr><td colSpan="6">No activity records found for the selected filters.</td></tr>
                        )}
                      </tbody>
                    </table>
                  </div>
                )}
                <p className="muted">Newest records appear first.</p>
                {renderRecordLimit('activities', activities)}
              </section>
            )}

            {/* Family management */}
            <section
              className="center-list management-section"
              id="families"
            >
              <div className="section-header">
                <h2>Family Records</h2>
                {isAdmin ? (
                  <select className="activity-filter" value={selectedCenterId} onChange={(e) => setSelectedCenterId(e.target.value)}>
                    <option value="all">All Centers</option>
                    {centers.map((center) => <option key={center.id} value={center.id}>{center.center_name}</option>)}
                  </select>
                ) : <span className="record-count">{visibleFamilies.length} records</span>}
              </div>

              {familyMessage && (
                <p className="success-message">{familyMessage}</p>
              )}
              {familyError && <p className="error">{familyError}</p>}

              {!isAdmin && (
                <form className="center-form" onSubmit={handleAddFamily}>
                  <h3>Register and Check In Family</h3>

                  <label>Family Name</label>
                  <input
                    value={newFamily.family_name}
                    onChange={(e) => setNewFamily({
                      ...newFamily,
                      family_name: e.target.value,
                    })}
                    placeholder="e.g. Dela Cruz Family"
                    required
                  />

                  <label>Head of Family</label>
                  <input
                    value={newFamily.head_of_family}
                    onChange={(e) => setNewFamily({
                      ...newFamily,
                      head_of_family: e.target.value,
                    })}
                    placeholder="Enter head of family"
                    required
                  />

                  <label>Number of Members</label>
                  <input
                    type="number"
                    min="1"
                    value={newFamily.member_count}
                    onChange={(e) => setNewFamily({
                      ...newFamily,
                      member_count: e.target.value,
                    })}
                    required
                  />

                  <label>Contact Number</label>
                  <input
                    type="tel"
                    value={newFamily.contact_number}
                    onChange={(e) => setNewFamily({
                      ...newFamily,
                      contact_number: e.target.value,
                    })}
                    placeholder="Optional"
                  />

                  <div className="form-actions">
                    <button type="submit" disabled={savingFamily}>
                      {savingFamily ? 'Checking In...' : 'Check In Family'}
                    </button>
                  </div>
                </form>
              )}

              <div className="table-wrapper">
                <table>
                  <thead>
                    <tr>
                      <th>Family Name</th>
                      {isAdmin && <th>Center</th>}
                      <th>Head of Family</th>
                      <th>Members</th>
                      <th>Contact</th>
                      <th>Status</th>
                      {isAdmin && <><th>Checked In</th><th>Checked Out</th></>}
                      {!isAdmin && <th>Action</th>}
                    </tr>
                  </thead>
                  <tbody>
                    {getDisplayedRecords('families', visibleFamilies).map((family) => (
                      <tr key={family.id}>
                        <td>{family.family_name}</td>
                        {isAdmin && <td>{centers.find((center) => Number(center.id) === Number(family.center_id))?.center_name || `Center #${family.center_id}`}</td>}
                        <td>{family.head_of_family}</td>
                        <td>{family.member_count}</td>
                        <td>{family.contact_number || '—'}</td>
                        <td>
                          <span className={`status ${
                            family.status === 'checked_in' ? 'open' : 'closed'
                          }`}>
                            {family.status.replace('_', ' ')}
                          </span>
                        </td>
                        {isAdmin && <><td>{family.check_in_date || '—'}</td><td>{family.check_out_date || '—'}</td></>}
                        {!isAdmin && (
                          <td>
                            {family.status === 'checked_in' && (
                              <button
                                className="edit-button"
                                onClick={() => handleCheckOut(family)}
                              >
                                Check Out
                              </button>
                            )}
                          </td>
                        )}
                      </tr>
                    ))}

                    {visibleFamilies.length === 0 && (
                      <tr>
                        <td colSpan={isAdmin ? 8 : 6}>
                          No family records found.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
              {renderRecordLimit('families', visibleFamilies)}
            </section>

            {/* Relief distribution management */}
            <section
              className="center-list management-section"
              id="relief"
            >
              <div className="section-header">
                <h2>Relief Distributions</h2>
                {isAdmin ? (
                  <select className="activity-filter" value={selectedCenterId} onChange={(e) => setSelectedCenterId(e.target.value)}>
                    <option value="all">All Centers</option>
                    {centers.map((center) => <option key={center.id} value={center.id}>{center.center_name}</option>)}
                  </select>
                ) : <span className="record-count">{visibleDistributions.length} records</span>}
              </div>

              {reliefMessage && (
                <p className="success-message">{reliefMessage}</p>
              )}
              {reliefError && <p className="error">{reliefError}</p>}

              {!isAdmin && (
                <form
                  className="center-form"
                  onSubmit={handleAddDistribution}
                >
                  <h3>Record Relief Distribution</h3>

                  <label>Family</label>
                  <select
                    value={newDistribution.family_id}
                    onChange={(e) => setNewDistribution({
                      ...newDistribution,
                      family_id: e.target.value,
                    })}
                    required
                  >
                    <option value="">Select a checked-in family</option>
                    {activeFamilies.map((family) => (
                      <option key={family.id} value={family.id}>
                        {family.family_name} - {family.head_of_family}
                      </option>
                    ))}
                  </select>

                  <label>Distribution Type</label>
                  <select
                    value={newDistribution.distribution_type}
                    onChange={(e) => setNewDistribution({
                      ...newDistribution,
                      distribution_type: e.target.value,
                    })}
                  >
                    <option value="Food Pack">Food Pack</option>
                    <option value="Water">Water</option>
                    <option value="Hygiene Kit">Hygiene Kit</option>
                    <option value="Clothing">Clothing</option>
                    <option value="Other">Other</option>
                  </select>

                  <label>Quantity</label>
                  <input
                    type="number"
                    min="1"
                    value={newDistribution.quantity}
                    onChange={(e) => setNewDistribution({
                      ...newDistribution,
                      quantity: e.target.value,
                    })}
                    required
                  />

                  <label>Distribution Date</label>
                  <input
                    type="date"
                    value={newDistribution.distribution_date}
                    onChange={(e) => setNewDistribution({
                      ...newDistribution,
                      distribution_date: e.target.value,
                    })}
                    required
                  />

                  <div className="form-actions">
                    <button
                      type="submit"
                      disabled={
                        savingDistribution || activeFamilies.length === 0
                      }
                    >
                      {savingDistribution
                        ? 'Saving...'
                        : 'Record Distribution'}
                    </button>
                  </div>
                </form>
              )}

              <div className="table-wrapper">
                <table>
                  <thead>
                    <tr>
                      <th>Family</th>
                      {isAdmin && <th>Center</th>}
                      <th>Distribution Type</th>
                      <th>Quantity</th>
                      <th>Date</th>
                    </tr>
                  </thead>
                  <tbody>
                    {getDisplayedRecords('distributions', visibleDistributions).map((item) => (
                      <tr key={item.id}>
                        <td>
                          {familyNames[item.family_id] ||
                            `Family #${item.family_id}`}
                        </td>
                        {isAdmin && <td>{centers.find((center) => Number(center.id) === Number(item.center_id))?.center_name || `Center #${item.center_id}`}</td>}
                        <td>{item.distribution_type}</td>
                        <td>{item.quantity}</td>
                        <td>{item.distribution_date}</td>
                      </tr>
                    ))}

                    {visibleDistributions.length === 0 && (
                      <tr>
                        <td colSpan={isAdmin ? 5 : 4}>
                          No relief distributions found.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
              {renderRecordLimit('distributions', visibleDistributions)}
            </section>
          </>
        )}
      </main>
    </div>
  )
}
