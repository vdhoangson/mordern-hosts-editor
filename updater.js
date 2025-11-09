const { autoUpdater } = require('electron-updater')
const { dialog } = require('electron')
const log = require('electron-log')

// Configure logging
autoUpdater.logger = log
autoUpdater.logger.transports.file.level = 'info'

// Configure auto updater
autoUpdater.autoDownload = false
autoUpdater.autoInstallOnAppQuit = true

let mainWindow = null

function initUpdater(win) {
  mainWindow = win

  // Check for updates on app start (after 3 seconds)
  setTimeout(() => {
    checkForUpdates()
  }, 3000)

  // Event listeners
  autoUpdater.on('checking-for-update', () => {
    log.info('Checking for update...')
    sendStatusToWindow('checking-for-update')
  })

  autoUpdater.on('update-available', info => {
    log.info('Update available:', info)
    sendStatusToWindow('update-available', info)

    // Show dialog to user
    dialog
      .showMessageBox(mainWindow, {
        type: 'info',
        title: 'Update Available',
        message: `A new version ${info.version} is available!`,
        detail: 'Would you like to download it now?',
        buttons: ['Download', 'Later'],
        defaultId: 0,
        cancelId: 1,
      })
      .then(result => {
        if (result.response === 0) {
          autoUpdater.downloadUpdate()
        }
      })
  })

  autoUpdater.on('update-not-available', info => {
    log.info('Update not available:', info)
    sendStatusToWindow('update-not-available', info)
  })

  autoUpdater.on('error', err => {
    log.error('Error in auto-updater:', err)
    sendStatusToWindow('error', { message: err.message })
  })

  autoUpdater.on('download-progress', progressObj => {
    let logMessage = `Download speed: ${progressObj.bytesPerSecond}`
    logMessage = `${logMessage} - Downloaded ${progressObj.percent}%`
    logMessage = `${logMessage} (${progressObj.transferred}/${progressObj.total})`
    log.info(logMessage)
    sendStatusToWindow('download-progress', progressObj)
  })

  autoUpdater.on('update-downloaded', info => {
    log.info('Update downloaded:', info)
    sendStatusToWindow('update-downloaded', info)

    // Show dialog to user
    dialog
      .showMessageBox(mainWindow, {
        type: 'info',
        title: 'Update Ready',
        message: 'Update downloaded successfully!',
        detail: 'The application will restart to install the update.',
        buttons: ['Restart Now', 'Later'],
        defaultId: 0,
        cancelId: 1,
      })
      .then(result => {
        if (result.response === 0) {
          autoUpdater.quitAndInstall(false, true)
        }
      })
  })
}

function sendStatusToWindow(status, data = null) {
  if (mainWindow && mainWindow.webContents) {
    mainWindow.webContents.send('update-status', { status, data })
  }
}

function checkForUpdates() {
  if (process.env.NODE_ENV === 'development') {
    log.info('Skip checking for updates in development mode')
    return
  }

  autoUpdater.checkForUpdates().catch(err => {
    log.error('Error checking for updates:', err)
  })
}

function checkForUpdatesManually() {
  autoUpdater.checkForUpdates().catch(err => {
    log.error('Error checking for updates:', err)
    dialog.showErrorBox('Update Check Failed', `Failed to check for updates: ${err.message}`)
  })
}

module.exports = {
  initUpdater,
  checkForUpdates,
  checkForUpdatesManually,
}
