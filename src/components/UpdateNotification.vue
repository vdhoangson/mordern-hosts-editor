<template>
  <v-snackbar v-model="snackbar" :timeout="-1" location="top" color="primary" multi-line>
    <div class="d-flex align-center">
      <v-icon class="mr-3">{{ getIcon() }}</v-icon>
      <div class="flex-grow-1">
        <div class="font-weight-bold">{{ title }}</div>
        <div v-if="message" class="text-caption">{{ message }}</div>
        <v-progress-linear
          v-if="status === 'download-progress' && progress"
          :model-value="progress.percent"
          color="white"
          class="mt-2"
          height="6"
        ></v-progress-linear>
      </div>
    </div>

    <template v-slot:actions>
      <v-btn v-if="status === 'update-available'" variant="text" @click="snackbar = false">
        {{ t('close') }}
      </v-btn>
      <v-btn v-if="status === 'update-not-available'" variant="text" @click="snackbar = false">
        {{ t('close') }}
      </v-btn>
    </template>
  </v-snackbar>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useI18n } from 'vue-i18n'

const { t } = useI18n()

const snackbar = ref(false)
const status = ref('')
const title = ref('')
const message = ref('')
const progress = ref(null)

let unsubscribe = null

const getIcon = () => {
  switch (status.value) {
    case 'checking-for-update':
      return 'mdi-cloud-search'
    case 'update-available':
      return 'mdi-cloud-download'
    case 'update-not-available':
      return 'mdi-cloud-check'
    case 'download-progress':
      return 'mdi-download'
    case 'update-downloaded':
      return 'mdi-check-circle'
    case 'error':
      return 'mdi-alert-circle'
    default:
      return 'mdi-information'
  }
}

const handleUpdateStatus = updateData => {
  status.value = updateData.status
  snackbar.value = true

  switch (updateData.status) {
    case 'checking-for-update':
      title.value = t('update.checking')
      message.value = ''
      break
    case 'update-available':
      title.value = t('update.available')
      message.value = updateData.data
        ? t('update.newVersion', { version: updateData.data.version })
        : ''
      break
    case 'update-not-available':
      title.value = t('update.notAvailable')
      message.value = t('update.upToDate')
      break
    case 'download-progress':
      title.value = t('update.downloading')
      progress.value = updateData.data
      message.value = updateData.data
        ? `${Math.round(updateData.data.percent)}% - ${formatBytes(updateData.data.transferred)}/${formatBytes(updateData.data.total)}`
        : ''
      break
    case 'update-downloaded':
      title.value = t('update.downloaded')
      message.value = t('update.readyToInstall')
      break
    case 'error':
      title.value = t('update.error')
      message.value = updateData.data?.message || t('update.checkFailed')
      break
  }
}

const formatBytes = bytes => {
  if (bytes === 0) return '0 Bytes'
  const k = 1024
  const sizes = ['Bytes', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i]
}

onMounted(() => {
  if (window.api && window.api.onUpdateStatus) {
    unsubscribe = window.api.onUpdateStatus(handleUpdateStatus)
  }
})

onUnmounted(() => {
  if (unsubscribe) {
    unsubscribe()
  }
})
</script>
