# [Rclone Sync](https://rclone.org)

Scheduled backup and sync of S3-compatible and other cloud storage using rclone.

## Prerequisites

> [!NOTE]  
> You may refer to [Orked](https://github.com/irfanhakim-as/orked) for help with setting up a Kubernetes cluster that meets all the following prerequisites.

- Kubernetes 1.19+ (1.27+ for the `rclone.timezone` setting to apply to job schedules)
- Helm 3.2.0+

---

## Preflight checklist

> [!IMPORTANT]  
> The following items are required to be set up prior to installing this chart.

### Decide on the remotes

Jobs copy data from one remote to another. Define every remote under `rclone.remotes`, and refer to them by name from `rclone.jobs`. An S3-compatible remote is configured as follows:

```yaml
rclone:
  remotes:
    source:
      type: "s3"
      provider: "SeaweedFS"
      endpoint: "s3.example.com"
      accessKeyId: "<access key>"
      secretAccessKey: "<secret key>"
      bucketLookup: "path"
    offsite:
      type: "s3"
      provider: "Other"
      endpoint: "s3.offsite.example.com"
      accessKeyId: "<access key>"
      secretAccessKey: "<secret key>"
```

Any other [storage backend](https://rclone.org/overview/) rclone supports can be used by setting `type` to the backend and providing its settings under `options`, using the option names from the rclone documentation (e.g. `host` and `user` for `sftp`). An option named `remote` can refer to another remote by the name it has under `rclone.remotes`, which is how a backend wraps another one (e.g. `alias` or `chunker`). To use an existing rclone configuration file instead, see [using an existing rclone configuration](#using-an-existing-rclone-configuration).

### Prepare the destination

Create the destination bucket on the offsite remote before the first run. Use dedicated credentials for each remote with the fewest permissions needed:

- Source: Permission to list and read every bucket that is backed up.
- Destination: Permission to list, read, write, and delete objects in the destination bucket only.

### Decide on encryption

> [!CAUTION]  
> Backups cannot be read or restored without the same `password` and `password2`. Store them separately from the destination (e.g. in a password manager) and never lose them.

To keep backups unreadable on the destination, add a `crypt` remote that wraps the destination remote and use it as the destination of the job:

```yaml
rclone:
  remotes:
    offsite-crypt:
      type: "crypt"
      remote: "offsite:backup"
      password: "<password>"
      password2: "<salt>"
```

File contents and, by default, file and directory names are encrypted before they leave the cluster. The passwords can be given in plain text.

---

## Recommended configurations

> [!NOTE]  
> The following configuration recommendations might not be the default settings for this chart but are **highly recommended**. Please carefully consider them before configuring your installation.

### Defining jobs

Each job generates a CronJob with its own schedule. A job that syncs every bucket of the source remote to the offsite remote looks like this:

```yaml
rclone:
  timezone: "Asia/Kuala_Lumpur"
  jobs:
    s3:
      schedule: "30 0 * * *"
      source:
        remote: "source"
      destination:
        remote: "offsite-crypt"
        path: ""
      exclude:
        - "scratch"
      check:
        enabled: true
```

- Leave `source.path` empty to back up every bucket on the source remote. The buckets are looked up on every run, so a bucket added later is included automatically. Use `include` and `exclude` to limit the buckets by name.
- Set `source.path` (e.g. `bucket/folder`) to back up a single bucket or folder.
- Set `operation` to `copy` to add and update files without ever deleting anything from the destination. The default is `sync`, which makes the destination an exact mirror.
- Job names and remote names must be valid Kubernetes names, and YAML words (e.g. `on`, `off`, `yes`, and `no`) must be quoted.

### Destination layout

Each job keeps the destination organised as follows, below `destination.path`:

```text
current/<bucket>/...                 exact mirror of the source bucket
archive/<bucket>/<YYYY-MM-DD>/...    files deleted or overwritten by the run on that date
```

When `source.path` is set, the layout is `current/...` and `archive/<YYYY-MM-DD>/...` instead. Every file that a sync would delete or overwrite is moved to the archive first and given a time suffix. Use a separate `destination.path` for each job that shares a destination.

Archived files are removed once their date is older than `retentionDays` (30 by default). Set `rclone.global.retentionDays`, or `archive.retentionDays` on a job, and set `archive.enabled` to `false` on a job to skip the archive.

### Safety limits

A sync never starts when the source remote returns no buckets, so an empty or unreachable source cannot empty the destination. A sync that would delete more than `maxDelete` files (1000 by default) per bucket fails instead. Set `rclone.global.maxDelete`, or `maxDelete` on a job, to match the expected change between runs.

A failed bucket does not stop the other buckets, and the job is reported as failed once it finishes.

### Verifying backups

Set `check.enabled` on a job to verify the destination against the source on its own schedule, which defaults to Sundays at 06:00. The check compares file contents and fails when anything differs. For a `crypt` destination, it reads every file of the source to compare it with the encrypted copy, so a check takes about as long as copying all the data. A source that struggles with many parallel reads can be given a lower `check.checkers`, which defaults to the `checkers` of the job.

The check skips files modified within the last `check.minAge`, since they may not have been synced yet. It defaults to `24h`, which suits the default daily sync. Set it to at least the interval between syncs, or to `off` to compare every file.

### Restoring data

A restore is a job with the source and destination swapped. Define it as suspended, so that it only runs when triggered, set its operation to `copy` so nothing on the destination is ever deleted, and set its layout to `plain` so the data is written to the destination as it is, without the `current` and `archive` directories:

```yaml
rclone:
  jobs:
    restore:
      operation: "copy"
      suspend: true
      layout: "plain"
      source:
        remote: "offsite-crypt"
        path: "current/media"
      destination:
        remote: "source"
        path: "media-restored"
```

Trigger the restore job when needed (see [running a job manually](#running-a-job-manually)). To restore every bucket, set `source.path` to `current` and leave `destination.path` empty. To recover a deleted or overwritten file, point `source.path` at its dated directory under `archive/`. Restore into a new bucket or folder first and confirm the data before moving it back.

### Notifications

Jobs can send a message through an [Apprise API](https://github.com/caronc/apprise-api) server when they finish or fail. Set the server URL, and either the key of a stored Apprise configuration or a list of Apprise service URLs:

```yaml
notifications:
  apprise:
    url: "http://apprise.example.com:8000"
    services:
      - "mailtos://smtp.gmail.com:587?user=user@example.com&pass=<password>&from=user@example.com&to=user@example.com"
```

Use `states` to limit the messages to `fail`, and `sendLogs` to leave the job log out of the message. Set `format` to `markdown` or `html` to send the message body in that format. The `finish` and `fail` titles and bodies can be customised, and `${JOB}` in a title is replaced with the job name. Service URLs are stored in the Secret as they usually contain credentials.

### Bandwidth and performance

Set `bandwidthLimit` to a rate (e.g. `"10M"`) or to a timetable (e.g. `"08:00,512k 23:00,off"`) to keep transfers from saturating a link. Raise `transfers` and `checkers` for buckets with many small files. All of these can be set globally under `rclone.global` or on a single job.

### Following progress

The job logs stream live, and print a progress line (transferred size, speed, and estimated time left) every minute. Set `statsInterval` to change the interval, which needs the log level `INFO` or `DEBUG`.

### Security context

The chart does not need to write anywhere except a temporary directory, so the pods can run as a non-root user with a read-only root filesystem:

```yaml
podSecurityContext:
  runAsUser: 65534
  runAsGroup: 65534
containerSecurityContext:
  runAsNonRoot: true
  readOnlyRootFilesystem: true
  allowPrivilegeEscalation: false
```

### Managing secrets separately

To keep sensitive values out of the values file, set `rclone.existingSecret` to the name of a Secret you manage yourself. Its keys must be environment variable names, and any key it sets takes precedence over the same setting in the values file:

- `RCLONE_CONFIG_<REMOTE>_ACCESS_KEY_ID`
- `RCLONE_CONFIG_<REMOTE>_SECRET_ACCESS_KEY`
- `RCLONE_CONFIG_<REMOTE>_PASSWORD`
- `RCLONE_CONFIG_<REMOTE>_PASSWORD2`
- `NOTIFY_SERVICES`

Replace `<REMOTE>` with the remote name in upper case, with any character other than a letter or number replaced by `_` (e.g. `offsite-crypt` becomes `OFFSITE_CRYPT`). Passwords are given in plain text. The remotes themselves are still declared under `rclone.remotes`, without their credentials.

### Using an existing rclone configuration

To use a complete rclone configuration file, store it under the key `rclone.conf` in a Secret and set `rclone.existingConfigSecret` to the name of that Secret. The file is mounted read-only and can be combined with remotes declared in the values file. Passwords in the file must be in the obscured form that `rclone config` produces.

### Compression

> [!CAUTION]  
> rclone marks its `compress` remote as experimental and warns that data may be lost. With rclone 1.76.0, a `zstd` upload of a compressible file did not finish and a `gzip` upload was stored without being compressed. Compression is not supported by this chart.

Data that is already compressed (e.g. Kopia, Borg, or archive files) gains nothing from a second pass. For other data, compress it at the source or let the backup tool that creates it do so.

### Reading from or writing to a volume

Mount a volume and use the `local` backend to back up files from a PersistentVolumeClaim, or to restore into one:

```yaml
extraVolumes:
  - name: "app-data"
    persistentVolumeClaim:
      claimName: "app-data-pvc"
extraVolumeMounts:
  - name: "app-data"
    mountPath: "/mnt/app/data"
    readOnly: true
rclone:
  remotes:
    app-data:
      type: "local"
  jobs:
    app-data:
      source:
        remote: "app-data"
        path: "/mnt/app/data"
      destination:
        remote: "offsite-crypt"
        path: "app-data"
```

### Additional settings

Any [rclone flag](https://rclone.org/flags/) without a chart value can be added to a job with `extraArgs`, and any rclone setting can be set as an environment variable:

```yaml
rclone:
  jobs:
    s3:
      extraArgs:
        - "--fast-list"
extraEnv:
  - name: "RCLONE_S3_CHUNK_SIZE"
    value: "64M"
```

---

## Application configurations

> [!NOTE]  
> The following configurations are expected or recommended to be set up from within the application after completing the installation.

### Running a job manually

Start a job without waiting for its schedule:

```sh
kubectl create job --namespace ${namespace} --from=cronjob/${releaseName}-rclone-sync-${jobName} ${releaseName}-rclone-sync-${jobName}-manual
```

Replace `${namespace}`, `${releaseName}`, and `${jobName}` accordingly. Use the name `${jobName}-check` to start the verification of a job.

Follow the progress of the job:

```sh
kubectl logs --namespace ${namespace} --follow job/${releaseName}-rclone-sync-${jobName}-manual
```

Replace `${namespace}`, `${releaseName}`, and `${jobName}` accordingly. Delete the manual job once it has finished:

```sh
kubectl delete job --namespace ${namespace} ${releaseName}-rclone-sync-${jobName}-manual
```

Replace `${namespace}`, `${releaseName}`, and `${jobName}` accordingly.

---

## How to add the chart repo

1. Add the repo to your local helm client:

    ```sh
    helm repo add moekai https://charts.moekai.com
    ```

2. Update the repo to retrieve the latest versions of the packages:

    ```sh
    helm repo update
    ```

---

## How to install or upgrade a chart release

1. Get the values file of the Rclone Sync chart or an existing installation (release).

    Get the latest Rclone Sync chart values file for a new installation:

    ```sh
    helm show values moekai/rclone-sync > values.yaml
    ```

    **Alternatively**, get the values file of an existing Rclone Sync release:

    ```sh
    helm get values ${releaseName} --namespace ${namespace} > values.yaml
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

2. Edit your Rclone Sync values file with the intended configurations:

    ```sh
    nano values.yaml
    ```

    Pay extra attention to the descriptions and sample values provided in the chart values file.

3. Install a new release for Rclone Sync or upgrade an existing Rclone Sync release:

    ```sh
    helm upgrade --install ${releaseName} moekai/rclone-sync --namespace ${namespace} --create-namespace --values values.yaml --wait
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

4. Verify that your Rclone Sync release has been installed:

    ```sh
    helm ls --namespace ${namespace} | grep "${releaseName}"
    ```

    Replace `${namespace}` and `${releaseName}` accordingly. This should return the release information if the release has been installed.

---

## How to uninstall a chart release

> [!CAUTION]  
> Uninstalling a release deletes its jobs and schedules. Data already written to the destination is not deleted.

1. Uninstall the desired release:

    ```sh
    helm uninstall ${releaseName} --namespace ${namespace} --wait
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

2. Verify that the release has been uninstalled:

    ```sh
    helm ls --namespace ${namespace} | grep "${releaseName}"
    ```

    Replace `${namespace}` and `${releaseName}` accordingly. This should return nothing if the release has been uninstalled.

---

## Chart configurations

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` | The scheduling constraints applied to Rclone Sync pods. |
| containerSecurityContext | object | `{}` | Security context applied at the Rclone Sync container level. |
| extraEnv | list | `[]` | Additional environment variables to be set on the Rclone container. |
| extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Rclone container. |
| extraVolumes | list | `[]` | Additional volumes to be added to Rclone Sync pods. |
| image.rclone.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Rclone container image. Default: `"IfNotPresent"`. |
| image.rclone.registry | string | `""` | The registry where the Rclone container image is hosted. Default: `"docker.io"`. |
| image.rclone.repository | string | `""` | The name of the repository that contains the Rclone container image used. Default: `"rclone/rclone"`. |
| image.rclone.tag | string | `""` | The tag that specifies the version of the Rclone container image used. Default: `Chart appVersion`. |
| imagePullSecrets | list | `[]` | Credentials used to securely authenticate and authorise the pulling of container images from private registries. |
| nodeSelector | object | `{}` | The node labels a node must have for Rclone Sync pods to be scheduled onto it. |
| notifications.apprise.fail.body | string | `""` | The body of the notification message. Default: `"Job failed. Check logs."`. |
| notifications.apprise.fail.title | string | `""` | The title of the notification message. Default: `"Rclone Sync [${JOB}] FAILED"`. |
| notifications.apprise.finish.body | string | `""` | The body of the notification message. Default: `"Job completed successfully."`. |
| notifications.apprise.finish.title | string | `""` | The title of the notification message. Default: `"Rclone Sync [${JOB}] finished"`. |
| notifications.apprise.key | string | `""` | The key of a stored Apprise configuration to notify. |
| notifications.apprise.format | string | `""` | The format of the notification message body. Default: `"text"`. |
| notifications.apprise.sendLogs | string | `""` | Specifies whether to include the job log in the notification message. Default: `"true"`. |
| notifications.apprise.services | list | `[]` | The Apprise service URLs to notify with each message. |
| notifications.apprise.states | list | `[]` | The states of a job that trigger a notification. Default: `["finish", "fail"]`. |
| notifications.apprise.tag | string | `""` | The tag of the stored Apprise configuration to notify. |
| notifications.apprise.url | string | `""` | The base URL of the Apprise API server. |
| podAnnotations | object | `{}` | Annotations to be applied to Rclone Sync pods. |
| podSecurityContext | object | `{}` | Security context applied at the pod level for Rclone Sync. |
| rclone.existingConfigSecret | string | `""` | The name of an existing Secret holding a complete rclone configuration file. |
| rclone.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| rclone.global.activeDeadlineSeconds | string | `""` | The maximum duration in seconds a job is allowed to run. |
| rclone.global.backoffLimit | string | `""` | The number of times a failed job is retried before it is marked as failed. Default: `"0"`. |
| rclone.global.bandwidthLimit | string | `""` | The bandwidth limit applied to transfers. |
| rclone.global.checkers | string | `""` | The number of checkers running in parallel. |
| rclone.global.failedJobsHistoryLimit | string | `""` | The number of failed jobs kept in the history of each CronJob. Default: `"3"`. |
| rclone.global.logLevel | string | `""` | The verbosity of the job logs. Default: `"INFO"`. |
| rclone.global.maxDelete | string | `""` | The maximum number of files a single sync is allowed to delete. Default: `"1000"`. |
| rclone.global.retentionDays | string | `""` | The number of days deleted and overwritten files are kept in the archive. Default: `"30"`. |
| rclone.global.statsInterval | string | `""` | The interval between the progress lines in the job logs. Default: `"1m"`. |
| rclone.global.successfulJobsHistoryLimit | string | `""` | The number of successful jobs kept in the history of each CronJob. Default: `"3"`. |
| rclone.global.transfers | string | `""` | The number of files transferred in parallel. |
| rclone.jobs | object | `{}` | A map of jobs that each generate a dedicated CronJob with their own schedule. Items: `.operation`, `.schedule`, `.suspend`, `.layout`, `.source`, `.destination`, `.include`, `.exclude`, `.archive`, `.check`, `.transfers`, `.checkers`, `.bandwidthLimit`, `.maxDelete`, `.retentionDays`, `.logLevel`, `.statsInterval`, `.backoffLimit`, `.activeDeadlineSeconds`, `.successfulJobsHistoryLimit`, `.failedJobsHistoryLimit`, `.extraArgs`. |
| rclone.remotes | object | `{}` | A map of remotes that jobs read from and write to. Items for the "s3" type: `.type`, `.provider`, `.endpoint`, `.ssl`, `.region`, `.accessKeyId`, `.secretAccessKey`, `.bucketLookup`, `.options`. Items for the "crypt" type: `.type`, `.remote`, `.password`, `.password2`, `.filenameEncryption`, `.directoryNameEncryption`, `.options`. |
| rclone.timezone | string | `""` | The timezone used for the Rclone Sync CronJob schedules and log timestamps. Default: `"UTC"`. |
| resources.rclone | object | `{}` | Rclone container resources. |
| serviceAccount.annotations | object | `{}` | Annotations to be applied to the created service account. |
| serviceAccount.create | bool | `false` | Specifies whether a service account should be created for Rclone Sync. |
| serviceAccount.name | string | `""` | The name of the service account used by Rclone Sync pods. Default: `"${.Release.Name}-rclone-sync"`. |
| tolerations | list | `[]` | The tolerations that allow Rclone Sync pods to be scheduled onto tainted nodes. |
