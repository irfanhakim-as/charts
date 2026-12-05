# Flex

Flex is a collection of curated services that aims to provide a complete home media server solution.

## Prerequisites

> [!NOTE]  
> You may refer to [Orked](https://github.com/irfanhakim-as/orked) for help with setting up a Kubernetes cluster that meets all the following prerequisites.

- Kubernetes 1.19+
- Helm 3.2.0+
- Longhorn 1.4.1+
- csi-driver-smb 1.14.0+

---

## Preflight checklist

> [!IMPORTANT]  
> The following items are required to be set up prior to installing this chart.

**This section does not apply to this chart.**

---

## Recommended configurations

> [!NOTE]  
> The following configuration recommendations might not be the default settings for this chart but are **highly recommended**. Please carefully consider them before configuring your installation.

1. Choose between enabling Jellyfin, Plex, both, or neither, should you choose to deploy one or both of these streaming services externally.

   - To enable Jellyfin, set `jellyfin.enabled: true` in the chart values file.

   - To enable Plex, set `plex.enabled: true` in the chart values file.

   - To disable both Jellyfin and Plex, set `jellyfin.enabled: false` and `plex.enabled: false` in the chart values file.

2. Disable qBittorrent and use an external qBittorrent server.

   - Set up an external qBittorrent server. Refer to [this](https://github.com/qbittorrent/qBittorrent/wiki/Running-qBittorrent-without-X-server-(WebUI-only,-systemd-service-set-up,-Ubuntu-15.04-or-newer)) guide on how to do so.

   - Exclude qBittorrent from the Flex installation by setting `qbt.enabled: false` in the chart values file.

      > [!IMPORTANT]  
      > Using an external qBittorrent server will require you to use SMB for either the global storage (**Preferred**) or alternatively, the downloads storage. Otherwise, you will encounter issues with Flex services such as Radarr and Sonarr not being able to access the downloaded media from the external qBittorrent server.

   - Using an external qBittorrent server helps avoid potential throttling issues with download/upload speeds.

3. Use the global storage instead of the downloads and media storage combo.

   - Enable the global storage by setting `storage.global.enabled: true` in the chart values file.

      > [!NOTE]  
      > Using the global storage will automatically override the downloads and media storage settings and their roles.

   - Using the global storage is highly recommended to ensure that features such as hard linking (in Radarr and Sonarr) work as intended. Otherwise, downloaded media from the downloads storage will be copied over to the media storage, consuming more storage space and time.

4. Use SMB with the global storage.

   - Going this route will require you to set up an external SMB share on your network or use an existing one. This SMB storage will be used as the primary storage for your media files.

   - Prepare a directory layout such as this on the root of your SMB share for your media files and downloads:

      ```sh
      Flex
      ├── Downloads
      │  ├── complete
      │  └── incomplete
      └── Media
         ├── Movies
         └── TV
      ```

      > [!IMPORTANT]  
      > Using SMB with a Flex storage means that the SMB share must be available and accessible on your network at all times for the Flex services to function properly.

   - Enable SMB for the Flex installation by setting `smb.enabled: true` in the chart values file.

   - Enable SMB for the global storage by setting `storage.global.smb: true` in the chart values file.

   - Configure the `smb` settings in the chart values file accordingly.

   - Update the `storage.global.subPath` setting in the chart values file to point to the root of your _Flex_ directory on the SMB share.

      > [!TIP]  
      > From the sample directory layout above, the `storage.global.subPath` value should be set to `"Flex"`.

   - Using SMB (for the global storage) is highly recommended (and in some cases, required) for several benefits:

     - Access and interact with your media files easily from any devices on your network.

     - Manage your storage space more effectively i.e. expanding and using the SMB share for other purposes, rather than allocating that storage space solely for the Flex installation.

     - Using SMB is **required** for Flex services to be able to access media files and downloads they need for their tasks when relying on an external server i.e. Jellyfin, Plex, or qBittorrent.

5. **(Optional)** Use Ingress for serving Flex services outside of your network.

   - Enable Ingress for the Flex installation by setting `ingress.enabled: true` in the chart values file.

   - Enable Ingress and specify the registered domain name for each Flex service by setting their corresponding `ingress` and `domain` settings in the chart values file:

     - For example, to enable ingress for Jackett: Set `jackett.ingress: true` and `jackett.domain` to the registered domain name corresponding to the service (i.e. `"jackett.example.com"`) in the chart values file.

      If any of the Flex services were deployed externally, you may exclude them from these configuration options.

   - Configure the rest of the `ingress` settings (i.e. `ingress.clusterIssuer`) in the chart values file as required by your cluster environment.

   - To use the Gateway API instead, set `httpRoute.enabled: true` and `<service>.httpRoute: true` for each service (i.e. `jackett.httpRoute: true`) alongside its domain settings, then configure the rest of the `httpRoute` settings in the chart values file as required.

6. **(Optional)** Use NodePort for serving Flex services exclusively within your network.

   - Set the service type of the Flex installation to NodePort by setting `service.type: "NodePort"` in the chart values file.

   - **(Optional)** Explicitly set the node port for each Flex service by updating their corresponding `service.nodePort` setting in the chart values file (i.e. `service.bazarr.nodePort: "30000"`). Otherwise, a random, available port will be allocated for each service.

   - Access any of the deployed Flex service from any device within your network by using the node IP and node port assigned to the corresponding service (i.e. `http://<node_ip>:<node_port>`).

7. **(Optional)** Enable Seerr for a streamlined experience for your users to request media.

   - Enable Seerr by setting `seerr.enabled: true` in the chart values file.

   - Seerr supports Jellyfin and Plex as media servers.

   - **(Optional)** Use PostgreSQL as the Seerr database by setting `seerr.db.type: "postgres"` alongside the `seerr.db.host`, `seerr.db.user`, and `seerr.db.password` settings in the chart values file.

8. **(Optional)** Sync watch state between multiple streaming services if you either have both Jellyfin and Plex servers, or multiple server instances for either of the two.

   - Enable JellyPlex-Watched by setting `jellyplexWatched.enabled: true` in the chart values file.

   - Configure the rest of the JellyPlex-Watched settings according to your setup by referring to the notes and sample values provided in the chart values file, and by referring to the [JellyPlex-Watched documentation](https://github.com/luigi311/JellyPlex-Watched).

9. **(Optional)** Enable ErsatzTV to broadcast your media collection in a Live TV format.

   - Enable ErsatzTV by setting `ersatztv.enabled: true` in the chart values file.

10. **(Optional)** Use the Recreate update strategy so that the previous pod releases its volumes before the new pod starts.

    - Set `updateStrategy.type: "Recreate"` in the chart values file.

11. **(Optional)** Keep sensitive values out of the chart values file by storing them in a Secret that you manage yourself.

    - Create a Secret in the release namespace with the environment variable names of the service as its keys.

    - Set the `existingSecret` setting of the service to the name of the Secret (i.e. `bazarr.existingSecret: "bazarr-secret"`). Any key set in the Secret takes precedence over the same setting in the chart values file.

12. **(Optional)** Add environment variables or volumes that the chart does not expose as settings.

    - Set `<service>.extraEnv` to add environment variables to a service container (i.e. `bazarr.extraEnv`).

    - Set `extraVolumes` to add volumes to the pod, and `<service>.extraVolumeMounts` to mount them on a service container (i.e. `bazarr.extraVolumeMounts`).

### Applying rules and policies to specific paths

With `httpRoute.enabled`, use the `extraRoutes` setting of a domain to give specific paths their own rules and policies (e.g. to allow the Sonarr API from a local network only):

```yaml
httpRoute:
  enabled: true
sonarr:
  enabled: true
  httpRoute: true
  domains:
    - name: "sonarr.example.com"
      extraRoutes:
        - name: "api"
          matches:
            - path:
                type: "PathPrefix"
                value: "/api"
          securityPolicy:
            authorization:
              defaultAction: "Deny"
              rules:
                - action: "Allow"
                  principal:
                    clientCIDRs:
                      - "192.168.0.0/16"
```

The `securityPolicy` and `backendTrafficPolicy` settings require [Envoy Gateway](https://gateway.envoyproxy.io). Every extra route requires a `name` and `matches`. Policies set on `httpRoute` or on a domain do not apply to extra routes, so repeat any that they also need. Use `extraRules` on a domain to add matches and filters to its main HTTPRoute.

---

## Application configurations

> [!NOTE]  
> The following configurations are expected or recommended to be set up from within the application after completing the installation.

### [Bazarr](https://www.bazarr.media)

> [!NOTE]  
> The following steps require you to have set up and configured [Radarr and Sonarr](#radarr--sonarr--lidarr) before proceeding.

1. Launch the Bazarr web interface.

2. In the **General** page under the **Settings** section, configure the following:

   - Authentication: `Form`.

   - Username: Fill in the desired username.

   - Password: Fill in a secure password.

   - Leave the rest of the settings as default.

   - Click the **Save** button.

3. Configure Radarr/Sonarr:

   - Click the **Radarr** or **Sonarr** menu item under the **Settings** section.

   - Use Radarr/Sonarr: Toggle the **Enabled** switch to enable Radarr/Sonarr.

   - API Key: Get the API key from the Radarr/Sonarr web interface at `Settings > General > Security > API Key` and paste it in this field.

   - Click the **Test** button to verify the settings.

   - Click the **Save** button.

   - If you are using an external server for Bazarr and have different paths to your media with Radarr/Sonarr, configure the Path Mapping settings:

     - Under the **Path Mappings** section, click the **Add** button.
     - Under **Radarr**/**Sonarr**, add the path to the folder where your Movie (Radarr) or TV (Sonarr) media is stored on Radarr/Sonarr i.e. `/flex/Media/Movie` or `/flex/Media/TV`.
     - Under **Bazarr**, add the path to the folder where your Movie (Radarr) or TV (Sonarr) media is stored on Bazarr i.e. `/movie` or `/tv`.
     - Click the **Save** button.

4. Configure the subtitle languages:

   - Click the **Languages** menu item under the **Settings** section.

   - Languages Filter: Type and select the desired language(s) for your subtitles i.e. `English`.

   - Languages Profiles: Click the **Add New Profile** button to add a new profile.

   - In the **Edit Languages Profile** form:

     - Name: Fill in the desired name for the profile i.e. `Master`.
     - Click the **Add Language** button to add the desired language(s) we've added earlier to the profile.
     - Configure the **Subtitles Type** (i.e. `Normal or hearing-impaired`) and **Exclude If Matching Audio** (i.e. `Disabled`) settings for each language(s) accordingly.
     - **(Optional)** Cutoff: Set one of the language(s) you have set as the cutoff language (don't download more subtitles when one of this language is already found) i.e. `English`.
     - **(Optional)** Use Original Format: Toggle the switch to enable it if you wish to retain the format of subtitles uploaded or extracted.
     - Click the **Save** button.

   - Under the **Default Settings** section:

     - Toggle the **Series** switch.
     - Expand the Series **Profile** dropdown and select the profile you've just created i.e. `Master`.
     - Toggle the **Movies** switch.
     - Expand the Movies **Profile** dropdown and select the profile you've just created i.e. `Master`.

   - Click the **Save** button.

5. Configure the subtitle providers:

   - Click the **Providers** menu item under the **Settings** section.

   - Under the **Providers** section, click the **+** button to add a new provider.

   - In the **Provider** form:

     - Select the desired provider from the dropdown and fill in the required fields accordingly (if any).

         > [!TIP]  
         > Recommended providers include `Embedded Subtitles`, `OpenSubtitles.com`, `Subscenter`, `Supersubtitles`, `TVSubtitles`, `Wizdom`, and `YIFY Subtitles`.

     - Click the **Save** button.

   - Click the **Save** button.

6. Configure the subtitles:

   - Click the **Subtitles** menu item under the **Settings** section.

   - Under the **Basic Options** section, configure the following:

     - Hearing-impaired subtitles extension: `.sdh`.

   - If you wish to extract embedded subtitles, and have added the `Embedded Subtitles` provider, under the **Embedded Subtitles Handling** section, configure the following:

     - Treat Embedded Subtitles as Downloaded: Toggle the corresponding switch to disable it.

   - Under the **Subzero Modifications** section, configure the following:

     - Common Fixes: Toggle the corresponding switch to enable it.

   - Under the **Synchronizarion / Alignement** section, configure the following:

     - Automatic Subtitles Synchronization: Toggle the corresponding switch to enable it.

   - Leave the rest of the settings as default.

   - Click the **Save** button.

7. Configure the scheduler settings:

   - Click the **Scheduler** menu item under the **Settings** section.

   - Under the **Disk Indexing** section, configure the following:

     - Update All Episode Subtitles from Disk: `Daily`.
     - Time of The Day (Episode): `4:00`
     - Use cached embedded subtitles parser results (Episode): Toggle the corresponding switch to enable it.
     - Update All Movie Subtitles from Disk: `Daily`.
     - Time of The Day (Movie): `5:00`
     - Use cached embedded subtitles parser results (Movie): Toggle the corresponding switch to enable it.

   - Leave the rest of the settings as default.

   - Click the **Save** button.

8. Create a backup of the Bazarr configuration:

   - Click the **System** menu item on the left, and then click the **Backups** link.

   - Click the **Backup Now** button.

   - Wait for the backup to be created, then click the name (link) of the newly created backup file to download it.

   - Store the backup file in a safe location.

---

### [ErsatzTV](https://ersatztv.org)

> [!NOTE]  
> The following steps require you to have set up and configured [Jellyfin](#jellyfin) before proceeding.

1. Launch the ErsatzTV web interface.

2. Connect your Jellyfin server with ErsatzTV:

   - Expand the **Media Sources** group on the left-hand side of the interface and select the **Jellyfin** option.

   - In the **Jellyfin Media Sources** page, click the **CONNECT JELLYFIN** button.

   - In the provided form, fill in the following:

     - Address: Fill in the address of the Jellyfin server (i.e. `http://localhost:8096`)
     - Api Key: Add an API key generated from the Jellyfin web interface at `Dashboard > Advanced > API Keys`

3. Synchronise Jellyfin media libraries with ErsatzTV:

   - Click the **Edit Libraries** button corresponding to the Jellyfin server.

   - Toggle the **Synchronize** switch corresponding to each library you wish to sync (i.e. **Movies** and **TV Shows**).

   - Click the **SAVE CHANGES** button to start the synchronisation process.

4. Once your media libraries have been synchronised, create a collection of media you wish to broadcast:

   - Expand the **Media Sources** group on the left-hand side of the interface and select either of the **TV Shows** or **Movies** option.

   - Select the checkbox corresponding to each media you wish to add to the collection.

   - Click the **ADD TO COLLECTION** button.

   - In the provided form, fill in the following:

     - Collection: Expand the dropdown and select the `(New Collection)` option if the collection has not been created
     - New Collection Name: Add a name for the collection (i.e. `Anime`)

   - Click the **ADD TO COLLECTION** button.

5. Create a channel that will broadcast your collection:

   - Click the **Channels** option on the left-hand side of the interface.

   - Click the **ADD CHANNEL** button.

   - In the provided form, fill in the following:

     - Number: Set a number for the channel (i.e. `100`)
     - Name: Set a name for the channel (i.e. `Anime`)
     - Progress Mode: Expand the dropdown and select the `Always` option
     - Streaming Mode: Expand the dropdown and select either the `HLS Segmenter` (Transcoding) or `HLS Direct` (Direct Play) option
     - Preferred Audio Language: Expand the dropdown and select a language for the channel (i.e. `English`)
     - Preferred Subtitle Language: Expand the dropdown and select a language for the channel (i.e. `English`)
     - Subtitle Mode: Expand the dropdown and select the `Any` option

   - Click the **ADD CHANNEL** button.

6. Add a broadcast schedule for your collection:

   - Expand the **Scheduling** group on the left-hand side of the interface and select the **Schedules** option.

   - In the **Add Schedule** form, configure the following:

     - Name: Add a name for the schedule (i.e. `Anime`)
     - Keep Multi-Part Episodes Together: Select the corresponding checkbox to enable it
     - Shuffle Schedule Items: Select the corresponding checkbox to enable it

   - Click the **ADD SCHEDULE** button.

   - Click the **ADD SCHEDULE ITEM** button.

   - In the **Schedule Item** form, configure the following:

     - Collection Type: Expand the dropdown and select the `Collection` option
     - Collection: Fill in the name of the collection you wish to schedule (i.e. `Anime`)
     - Playback Order: Expand the dropdown and select the `Shuffle In Order` option
     - Preferred Audio Language: Expand the dropdown and select a language for the collection schedule (i.e. `English`)
     - Preferred Subtitle Language: Expand the dropdown and select a language for the collection schedule (i.e. `English`)
     - Subtitle Mode: Expand the dropdown and select the `Any` option

   - Click the **SAVE CHANGES** button.

7. Create a playout to start broadcasting:

   - Expand the **Scheduling** group on the left-hand side of the interface and select the **Playouts** option.

   - In the **Add Playout** form, configure the following:

     - Channel: Expand the dropdown and select the channel you wish to broadcast to (i.e. `Anime`)
     - Schedule: Expand the dropdown and select the schedule you wish to assign (i.e. `Anime`)

   - Click the **ADD PLAYOUT** button.

8. Add your TV channels to the streaming service (i.e. Jellyfin):

   - From the top right-hand corner of the web interface of ErsatzTV, do the following:

     - Right click the **M3U** link item, select the **Copy Link** option, and take note of the link
     - Right click the **XMLTV** link item, select the **Copy Link** option, and take note of the link

   - Launch and log into the Jellyfin web interface as an administrator.

   - Navigate to the **Settings** menu by clicking your profile icon, and select the **Dashboard** option under the **Administration** section.

   - Under the **Live TV** section on the left-hand side of the interface, select the **Live TV** option.

   - Click the **+** button corresponding to the **Tuner Devices** section.

   - In the **Live TV Tuner Setup** form, configure the following:

     - Tuner type: Expand the dropdown and select the `M3U Tuner` option
     - File or URL: Paste in the **M3U** link you had copied earlier from ErsatzTV

   - Click the **Save** button.

   - Click the **+** button corresponding to the **TV Guide Data Providers** section.

   - Select the `XMLTV` option.

   - In the **Xml TV** form, configure the following:

     - File or URL: Paste in the **XMLTV** link you had copied earlier from ErsatzTV

   - Click the **Save** button.

---

### [Jackett](https://github.com/Jackett/Jackett) (and [FlareSolverr](https://github.com/FlareSolverr/FlareSolverr))

1. Launch the Jackett web interface.

2. Configure the following in the **Jackett Configuration** section:

   - Admin password: Add a secure password and click the **Set Password** button.

   - Blackhole directory: `/downloads/` or `/flex/Downloads/`.

   - FlareSolverr API URL: `http://localhost:8191`.

      > [!IMPORTANT]  
      > The FlareSolverr API URL value assumes that you include the built-in FlareSolverr server (`flaresolverr.enabled: true`) in your installation. If you are using an external FlareSolverr server, replace the value with the actual address to the FlareSolverr server. If neither is the case, you may leave said field empty.

   - Click the **Apply server settings** button.

3. Add indexers to the Jackett server:

   - From the dashboard, click the **Add Indexer** button.

   - In the **Select an indexer to setup** popup, expand the **Type** dropdown and select **Public**.

   - Expand the **Categories** dropdown and select the **TV** category.

   - Select the checkbox corresponding to the desired indexers, and click the **Add Selected** button at the bottom of the list.

   - Repeat these steps for the **Movies** category.

4. Test the indexers by clicking the **Test All** button on the dashboard.

5. Remove any indexer that consistently fails the test by clicking the **Delete** (trash can) button corresponding to the indexer.

---

### [Jellyfin](https://jellyfin.org)

> [!IMPORTANT]  
> Some of the following steps can be skipped or modified if you are using an external Jellyfin server.

1. Launch the Jellyfin web interface.

2. Go through the initial server setup including creating the default administrator account.

3. In the **Set up your media libraries** step, configure the following:

   - Click the **Add Media Library** button.

   - Content type: Expand the dropdown and select `Movies`.

   - Display name: `Movies`.

   - Library Settings:

     - Enable the library: Check the corresponding checkbox to enable it.
     - Enable real time monitoring: Check the corresponding checkbox to enable it.
     - Save artwork into media folders: Uncheck the corresponding checkbox to disable it.

   - Trickplay:

     - Enable trickplay image extraction: Check the corresponding checkbox to enable it.

   - Subtitle Downloads:

     - Save subtitles into media folders: Check the corresponding checkbox to enable it.

   - Click the corresponding **+** button to **Folders** and configure the following:

     - Folder: Navigate to the folder where your movie media is stored i.e. `/data/Movies` or `/flex/Media/Movies`.
     - Click the **Ok** button.

   - Make other configuration changes as you see fit, then click the **Ok** button.

   - Repeat the same steps for the **TV Shows** library with the corresponding folder where your TV media is stored i.e. `/data/TV` or `/flex/Media/TV`.

   - Click the **Next** button once you have added all of your media libraries.

4. In the **Set up Remote Access** step, configure the following:

   - Allow remote connections to this server: Check the corresponding checkbox to enable it.

   - Enable automatic port mapping: Uncheck the corresponding checkbox to disable it.

   - Click the **Next** button.

5. Finish the rest of the Jellyfin setup as you see fit.

---

### [Plex](https://www.plex.tv)

> [!IMPORTANT]  
> Some of the following steps can be skipped or modified if you are using an external Plex server.

1. Log in and [acquire the secret Claim Token from Plex](https://www.plex.tv/claim). This token is required to authenticate the server with your Plex account, and is only valid for 4 minutes. Use this token for the `plex.claim` setting in your installation.

   > [!NOTE]  
   > Skip this step if you are using an external Plex server.

2. Launch the Plex web interface.

3. Go through the initial server setup, and disable the **Allow me to access my media outside my home** option.

4. Head to **Settings > Server > Network** and configure the following:

   - Enable Relay: `Disabled`.

   - Custom server access URLs: Enter the domain name of the Plex server i.e. `https://plex.example.com`.

      > [!NOTE]  
      > You may skip this setting if your Plex server does not have a domain name set up.

   - Click the **Save Changes** button.

5. Head to **Settings > Server > Libraries** and configure the following:

   - Click the **Add Library** button.

   - Select type:

     - Library type: `Movies`.
     - Name: `Movies`.
     - Language: `English`.
     - Click the **Next** button.

   - Add folders:

     - Click the **Browse for Media Folder** button.
     - Navigate to the folder where your movie media is stored i.e. `/data/Movies` or `/flex/Media/Movies`.
     - Click the **Add** button.
     - Click the **Add Library** button.

   - Repeat the same steps for the **TV Shows** library with the corresponding folder where your TV media is stored i.e. `/data/TV` or `/flex/Media/TV`.

---

### [qBittorrent](https://www.qbittorrent.org)

> [!NOTE]  
> Even if you are using an external qBittorrent server, follow these steps to ensure said server is properly configured.

1. Log into the qBittorrent web interface using the temporary password provided in the logs.

2. Click the **Options** button (gear cog icon).

3. In the newly opened **Options** window, navigate to the **Web UI** tab:

   - Under the **Authentication** section, set a new **Username** and **Password** accordingly.

4. Navigate to the **Downloads** tab and configure the following:

   - Default Torrent Management Mode: `Automatic`.

   - When Torrent Category changed: `Relocate torrent`.

   - When Default Save Path changed: `Relocate affected torrents`.

   - When Category Save Path changed: `Relocate affected torrents`.

   - Use Subcategories: `Enabled`.

   - Default Save Path: `/downloads/complete` or `/flex/Downloads/complete`.

   - Keep incomplete torrents in: `/downloads/incomplete` or `/flex/Downloads/incomplete`.

   - Run external program on torrent finished: `/usr/bin/unrar x -r -y "%D*.rar" "%D"`

      > [!IMPORTANT]  
      > If you are using an external qBittorrent server, ensure that `unrar` is installed on the server.

5. Navigate to the **BitTorrent** tab and configure the following:

   - Torrent Queueing: `Enabled`.

   - Maximum active downloads: `5`.

   - Maximum active uploads: `5`.

   - Maximum active torrents: `10`.

   - Do not count slow torrents in these limits: `Enabled`.

   - When ratio reaches: `1` (the higher the better for other peers).

   - When total seeding time reaches: `1440 minutes` (the higher the better for other peers).

   - then: `Pause torrent`.

6. Click the **Save** button to apply the changes.

---

### [Radarr](https://radarr.video) / [Sonarr](https://sonarr.tv) / [Lidarr](https://lidarr.audio)

> [!NOTE]  
> The following steps require you to have set up and configured [Jackett](#jackett-and-flaresolverr), [Jellyfin](#jellyfin) or [Plex](#plex), and [qBittorrent](#qbittorrent) before proceeding.

1. Launch the Radarr/Sonarr/Lidarr web interface.

2. In the **Authentication Required** form:

   - Authentication Method: `Forms (Login Page)`.

   - Authentication Required: `Enabled`.

   - Username: Fill in the desired username.

   - Password: Fill in a secure password.

   - Password Confirmation: Repeat the password for confirmation.

   - Click the **Save** button.

3. Add indexers to Radarr/Sonarr/Lidarr:

   - Click the **Settings** menu item on the left, and then click the **Indexers** link.

   - Under the **Indexers** section, click the **+** button to add a new indexer.

   - Under **Torrents**, click **Torznab**.

   - In the **Add Indexer - Torznab** form:

     - Name: Pick an indexer you have added to Jackett and add its name to this field.

     - URL: Pick an indexer you have added to Jackett and paste the URL acquired from the indexer's corresponding **Copy Torznab Feed** button here.

        > [!TIP]  
        > If your Jackett service runs on a domain i.e. through Ingress, you may replace the domain name (i.e. `https://jackett.example.com`) with localhost and Jackett's service port (i.e. `http://localhost:9117`).

     - API Key: Copy the API key from Jackett and paste it in this field.

     - Categories: Expand the dropdown and select all **Movie** (Radarr), **TV** and **Anime** (Sonarr), or **Audio** (Lidarr) related categories.

     - **(Sonarr)** Anime Categories: Expand the dropdown and select all **Anime** related categories.

     - **(Sonarr)** Anime Standard Format Search: `Enabled` if the indexer has Anime related categories selected.

     - Leave the rest of the fields as default.

     - Click the **Test** button to verify the settings and wait for a green checkmark indicating that the test was successful.

     - Click the **Save** button.

     - Repeat the last step for each indexer you wish to add from Jackett.

4. Add a download client to Radarr/Sonarr/Lidarr:

   - Click the **Settings** menu item on the left, and then click the **Download Clients** link.

   - Under the **Download Clients** section, click the **+** button to add a new download client.

   - Under **Torrents**, click **qBittorrent**.

   - In the **Add Download Client - qBittorrent** form:

     - Host: The address of the qBittorrent server i.e. `localhost` (if `qbt.enabled: true`) or the address of the external qBittorrent server.

     - Port: The port of the qBittorrent server i.e. `8080`.

     - Username: Fill in the username you set for qBittorrent.

     - Password: Fill in the password you set for qBittorrent.

     - Remove Completed: `Enabled`.

     - Leave the rest of the fields as default.

     - Click the **Test** button to verify the settings and wait for a green checkmark indicating that the test was successful.

     - Click the **Save** button.

   - If you're using an external qBittorrent server and require path mapping, locate the **Remote Path Mappings** section in the **Download Clients** page:

     - Click the **+** button to add a new path mapping.

     - In the **Add Remote Path Mapping** form:

       - Host: Expand the dropdown and select the qBittorrent server.

       - Remote Path: Set the parent folder where your media is downloaded to on the qBittorrent server i.e. `/downloads/`.

       - Local Path: Set the path to the same parent folder where it is mounted on the Radarr/Sonarr/Lidarr container i.e. `/flex/Downloads/`.

       - Click the **Save** button.

5. **(Optional)** Add a connection to Jellyfin from Radarr/Sonarr/Lidarr:

   - Click the **Settings** menu item on the left, and then click the **Connect** link.

   - Under the **Connections** section, click the **+** button to add a new connection.

   - Under **Add Connection**, click **Emby / Jellyfin**.

   - In the **Add Connection - Emby / Jellyfin** form:

     - Host: `localhost`.

         > [!NOTE]  
         > If you are using an external Jellyfin server, replace the value with the actual address to the Jellyfin server.

     - API Key: Add an API key generated from the Jellyfin web interface at `Dashboard > Advanced > API Keys`.

     - Click the **Test** button to verify the settings and wait for a green checkmark indicating that the test was successful.

     - If you're using an external Jellyfin server and require path mapping:

       - Map Paths From: Add the path to the parent folder where your media are stored on Flex i.e. `/flex/Media`.

       - Map Paths To: Add the path to the parent folder where your media are stored on the external Jellyfin server i.e. `/data`.

     - Click the **Save** button.

6. **(Optional)** Add a connection to Plex from Radarr/Sonarr/Lidarr:

   - Click the **Settings** menu item on the left, and then click the **Connect** link.

   - Under the **Connections** section, click the **+** button to add a new connection.

   - Under **Add Connection**, click **Plex Media Server**.

   - In the **Add Connection - Plex Media Server** form:

     - Host: `localhost`.

         > [!NOTE]  
         > If you are using an external Plex server, replace the value with the actual address to the Plex server.

     - Authenticate with Plex.tv: Click the corresponding button and log in with your Plex account.

     - Click the **Test** button to verify the settings and wait for a green checkmark indicating that the test was successful.

     - If you're using an external Plex server and require path mapping:

       - Map Paths From: Add the path to the parent folder where your media are stored on Flex i.e. `/flex/Media`.

       - Map Paths To: Add the path to the parent folder where your media are stored on the external Plex server i.e. `/data`.

     - Click the **Save** button.

7. Configure the media management settings on Radarr/Sonarr/Lidarr:

   - Radarr/Sonarr:

     - Click the **Settings** menu item on the left, and then click the **Media Management** link.

     - Under the **Importing** section:

       - Import Extra Files: Toggle the corresponding checkbox to enable it.
       - Import Extra Files: Add a comma-separated list of file extensions you wish to include in the import i.e. `srt`.

     - Click the **Add Root Folder** button to add a folder.

     - In the **File Browser** form, locate and select the folder where your Movie media (Radarr) (i.e. `/data/Movies` or `/flex/Media/Movies`) or TV media (Sonarr) (i.e. `/data/TV` or `/flex/Media/TV`) is stored (same as the one used for Jellyfin and Plex), and click the **Ok** button.

     - Under the **Movie Naming** (Radarr) or **Episode Naming** (Sonarr) section, set the **Rename Movies/Episodes** option to `Enabled`.

     - Click the **Save Changes** button.

   - Lidarr:

     - Click the **Settings** menu item on the left, and then click the **Media Management** link.

     - Under the **Track Naming** section:

       - Rename Tracks: Select to enable the checkbox to allow renaming the existing file names.

     - Click the **Add Root Folder** button to add a folder.

     - In the **Add Root Folder** form, configure the following:

       - Name: Set a unique, descriptive name for the folder (i.e. `Music`).
       - Path: Click the **Folder** icon to launch the **File browser** and select the folder where your Music media (i.e. `/data/Music` or `/flex/Media/Music`) is stored (same as the one used for Jellyfin and Plex), and click the **Ok** button.

       Click the **Save** button to add the folder.

     - Click the **Save Changes** button.

8. Configure quality profiles on Radarr/Sonarr/Lidarr:

   - Click the **Settings** menu item on the left, and then click the **Profiles** link.

   - Under the **Quality Profiles** section, delete any profiles you may not want i.e. `Any`, `HD - 720p/1080p`, `HD-720p`, `SD`, and `Ultra-HD` by opening said profile and clicking the **Delete** button.

      > [!TIP]  
      > You may also configure any existing profiles or add new ones to better suit your preferences, make sure to click the **Save** button after making any changes.

9. Create a backup of the Radarr/Sonarr/Lidarr configuration:

   - Click the **System** menu item on the left, and then click the **Backup** link.

   - In the **Backup** page, click the **Backup Now** button.

   - Wait for the backup to be created, then click the name (link) of the newly created backup file to download it.

   - Store the backup file in a safe location.

10. Add a media for download (i.e. using qBittorrent) and streaming (i.e. using Jellyfin or Plex):

   - Click the **Movies** (Radarr), **Series** (Sonarr), or **Library** (Lidarr) menu item on the left, and then click the **Add New** link.

   - In the provided search bar, search for the media you wish to download and add to Jellyfin or Plex, and select it from the search results.

   - In the selected media's details modal, leave the form as default or configure accordingly, and click the corresponding **Add** button.

      > [!TIP]  
      > If you'd like it to start searching and downloading, select to enable the corresponding **Start search** checkbox in the form.

   - **Alternatively**, the recommended method of adding Movies (Radarr) or TV series (Sonarr) is to request them on [Seerr](#seerr).

---

### [Seerr](https://docs.seerr.dev)

> [!NOTE]  
> The following steps require you to have set up and configured [Jellyfin](#jellyfin) or [Plex](#plex), [Radarr, and Sonarr](#radarr--sonarr--lidarr) before proceeding.

1. Launch the Seerr web interface and choose the server type (i.e. Jellyfin) by selecting their corresponding **Configure** button, and proceeding to login to the selected server.

2. In the **Configure Media Server** section:

   - **Jellyfin Libraries**:

     - Click the **Sync Libraries** button.

     - Toggle the corresponding switches to each media library you wish to enable (i.e. **Movies** and **TV Shows**).

   - **Manual Library Scan**:

     - Click the **Start Scan** button to perform the initial, full library scan.

   - **Jellyfin Settings**:

     - API key: This setting should have already been prefilled with a dedicated Jellyfin API key generated for and by Seerr.

     - External URL: If your Jellyfin server deployed by Flex or externally has a public domain name, add it here (i.e. `https://jellyfin.example.com`).

     - Click the **Save Changes** button.

   - Click the **Continue** button.

3. In the **Configure Services** page:

   - **Radarr Settings**:

      Click the **Add Radarr Server** button and configure the following:

     - Default Server: `Enabled`.
     - 4K Server: `Disabled`.
     - Server Name: `Radarr`.
     - Hostname or IP Address: `localhost`.
     - Port: `7878`.
     - Use SSL: `Disabled`.
     - API Key: Get the API key from the Radarr web interface at `Settings > General > Security > API Key` and paste it in this field.

      Click the **Test** button to verify and load some data from the Radarr server based on the current settings, then continue:

     - Quality Profile: Expand the dropdown and select the desired quality profile i.e. `HD-1080p`.
     - Root Folder: Expand the dropdown and select the folder where your Movie media is stored i.e. `/data/Movies` or `/flex/Media/Movies`.
     - Minimum Availability: `Announced`.
     - Enable Scan: `Enabled`.
     - Enable Automatic Search: `Enabled`.

      Click the **Add Server** button to complete the Radarr server configuration.

   - **Sonarr Settings**:

      Click the **Add Sonarr Server** button and configure the following:

     - Default Server: `Enabled`.
     - 4K Server: `Disabled`.
     - Server Name: `Sonarr`.
     - Hostname or IP Address: `localhost`.
     - Port: `8989`.
     - Use SSL: `Disabled`.
     - API Key: Get the API key from the Sonarr web interface at `Settings > General > Security > API Key` and paste it in this field.

      Click the **Test** button to verify and load some data from the Sonarr server based on the current settings, then continue:

     - Quality Profile: Expand the dropdown and select the desired quality profile i.e. `HD-1080p`.
     - Root Folder: Expand the dropdown and select the folder where your TV media is stored i.e. `/data/TV` or `/flex/Media/TV`.
     - Language Profile: `Deprecated`.
     - Anime Quality Profile: Expand the dropdown and select the desired quality profile i.e. `HD-1080p`.
     - Anime Root Folder: Expand the dropdown and select the folder where your TV media is stored i.e. `/data/TV` or `/flex/Media/TV`.
     - Season Folders: `Enabled`.
     - Enable Scan: `Enabled`.
     - Enable Automatic Search: `Enabled`.

      Click the **Add Server** button to complete the Sonarr server configuration.

   - Click the **Finish Setup** button.

4. To request a Movie or TV series to be added to your media server (i.e. Jellyfin or Plex):

   - In the **Discover** page of the Seerr web interface, search for the Movie or TV series.

   - From the **Search Results**, locate and click the Movie or TV series.

   - In the selected media's details page, click the **Request** button.

   - Click the **Request** button in the confirmation modal.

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

> [!IMPORTANT]  
> To prevent a potential issue with attaching/mounting volumes to multiple nodes, you may need to set the value of `replicaCount` to `"0"` in the release values file before upgrading. After the upgrade is complete, revert the value back to its previous setting and upgrade the chart once again to complete the upgrade process.

1. Get the values file of the Flex chart or an existing installation (release).

    Get the latest Flex chart values file for a new installation:

    ```sh
    helm show values moekai/flex > values.yaml
    ```

    **Alternatively**, get the values file of an existing Flex release:

    ```sh
    helm get values ${releaseName} --namespace ${namespace} > values.yaml
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

2. Edit your Flex values file with the intended configurations:

    ```sh
    nano values.yaml
    ```

    Pay extra attention to the descriptions and sample values provided in the chart values file.

3. Install a new release for Flex or upgrade an existing Flex release:

    ```sh
    helm upgrade --install ${releaseName} moekai/flex --namespace ${namespace} --create-namespace --values values.yaml --wait
    ```

    Replace `${releaseName}` and `${namespace}` accordingly.

4. Verify that your Flex release has been installed:

    ```sh
    helm ls --namespace ${namespace} | grep "${releaseName}"
    ```

    Replace `${namespace}` and `${releaseName}` accordingly. This should return the release information if the release has been installed.

---

## How to uninstall a chart release

> [!CAUTION]  
> Uninstalling a release will irreversibly delete all the resources associated with the release, including any persistent data.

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
| affinity | object | `{}` | The scheduling constraints applied to Flex pods. |
| bazarr.containerSecurityContext | object | `{}` | Security context applied at the Bazarr container level. |
| bazarr.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Bazarr container. Items: `.mountPath`, `.subPath`, `.config`. |
| bazarr.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Bazarr data storage. Default: `"${.Release.Name}-flex-bazarr-data-pvc"`. |
| bazarr.dataMountPath | string | `""` | The path where the data storage should be mounted on the Bazarr container. |
| bazarr.dataStorage | string | `""` | The amount of persistent storage allocated for the Bazarr data storage. |
| bazarr.domains | list | `[]` | The list of ingress domain configurations for the Bazarr server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| bazarr.enabled | bool | `true` | Specifies whether Bazarr should be deployed or excluded in case an external Bazarr server is used. |
| bazarr.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| bazarr.extraEnv | list | `[]` | Additional environment variables to be set on the Bazarr container. |
| bazarr.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Bazarr container. |
| bazarr.httpRoute | bool | `false` | Specifies whether the Bazarr service should be served publicly using an HTTPRoute. |
| bazarr.ingress | bool | `false` | Specifies whether the Bazarr service should be served publicly using an Ingress. |
| ersatztv.allowSharedPlexServers | string | `""` | Specifies whether Plex servers shared by other users should be available as media sources. |
| ersatztv.baseUrl | string | `""` | The base path that ErsatzTV is served from when behind a reverse proxy. |
| ersatztv.containerSecurityContext | object | `{}` | Security context applied at the ErsatzTV container level. |
| ersatztv.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the ErsatzTV container. Items: `.mountPath`, `.subPath`, `.config`. |
| ersatztv.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the ErsatzTV data storage. Default: `"${.Release.Name}-flex-ersatztv-data-pvc"`. |
| ersatztv.dataMountPath | string | `""` | The path where the data storage should be mounted on the ErsatzTV container. Default: `"/root/.local/share/ersatztv"`. |
| ersatztv.dataStorage | string | `""` | The amount of persistent storage allocated for the ErsatzTV data storage. |
| ersatztv.disableVulkan | string | `""` | Specifies whether Vulkan hardware acceleration should be disabled. |
| ersatztv.domains | list | `[]` | The list of ingress domain configurations for the ErsatzTV server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| ersatztv.enabled | bool | `false` | Specifies whether ErsatzTV should be deployed or excluded in case an external ErsatzTV server is used. |
| ersatztv.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| ersatztv.extraEnv | list | `[]` | Additional environment variables to be set on the ErsatzTV container. |
| ersatztv.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the ErsatzTV container. |
| ersatztv.httpRoute | bool | `false` | Specifies whether the ErsatzTV service should be served publicly using an HTTPRoute. |
| ersatztv.ingress | bool | `false` | Specifies whether the ErsatzTV service should be served publicly using an Ingress. |
| ersatztv.jellyfinEnableStats | string | `""` | Specifies whether to collect statistics when scanning a Jellyfin library. |
| ersatztv.jellyfinPageSize | string | `""` | The number of items requested per page when scanning a Jellyfin library. |
| ersatztv.maximumUploadMb | string | `""` | The maximum size in megabytes of a file that can be uploaded to ErsatzTV. |
| extraVolumes | list | `[]` | Additional volumes to be added to Flex pods. |
| flaresolverr.browserWaitTimeout | string | `""` | The number of seconds to wait for the web browser to reach an expected page state on each attempt. |
| flaresolverr.captchaSolver | string | `""` | The method used to solve captchas when one is encountered. |
| flaresolverr.containerSecurityContext | object | `{}` | Security context applied at the FlareSolverr container level. |
| flaresolverr.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the FlareSolverr container. Items: `.mountPath`, `.subPath`, `.config`. |
| flaresolverr.disableMedia | string | `""` | Specifies whether the web browser should skip loading images, CSS, and other media to save network bandwidth. |
| flaresolverr.enabled | bool | `true` | Specifies whether FlareSolverr should be deployed or excluded in case an external FlareSolverr server is used. |
| flaresolverr.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| flaresolverr.extraEnv | list | `[]` | Additional environment variables to be set on the FlareSolverr container. |
| flaresolverr.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the FlareSolverr container. |
| flaresolverr.headless | string | `""` | Specifies whether the web browser should run in headless mode. |
| flaresolverr.lang | string | `""` | The language used in the web browser. |
| flaresolverr.logFile | string | `""` | The path of the file to capture the FlareSolverr logs to. |
| flaresolverr.logHtml | string | `""` | Specifies whether to log all HTML that passes through the proxy. Default: `"false"`. |
| flaresolverr.logLevel | string | `""` | The verbosity level of the FlareSolverr logs. Default: `"info"`. |
| flaresolverr.proxyPassword | string | `""` | The password used to authenticate with the proxy. |
| flaresolverr.proxyUrl | string | `""` | The URL of the proxy that the web browser should connect through. |
| flaresolverr.proxyUsername | string | `""` | The username used to authenticate with the proxy. |
| flaresolverr.testUrl | string | `""` | The URL requested on start to verify that the web browser is working. |
| global.gid | string | `""` | The group ID used to run the Flex containers. Default: `"1000"`. |
| global.timezone | string | `""` | The timezone applied to all Flex containers for general operations. Default: `"Etc/UTC"`. |
| global.uid | string | `""` | The user ID used to run the Flex containers. Default: `"1000"`. |
| global.umask | string | `""` | The umask applied to files created by the LinuxServer.io containers. |
| httpRoute.annotations | object | `{}` | Annotations to be applied to every HTTPRoute. |
| httpRoute.backendTrafficPolicy | object | `{}` | Additional BackendTrafficPolicy spec applied to all HTTPRoute resources. |
| httpRoute.enabled | bool | `false` | Specifies whether HTTPRoute should be enabled for hosting Flex services. |
| httpRoute.gatewayName | string | `""` | The name of the Gateway that the HTTPRoute resources are attached to. Default: `"envoy-gateway"`. |
| httpRoute.gatewayNamespace | string | `""` | The namespace of the Gateway that the HTTPRoute resources are attached to. Default: `"envoy-gateway-system"`. |
| httpRoute.sectionName | string | `""` | The name of the Gateway listener that the HTTPRoute resources are attached to. |
| httpRoute.securityPolicy | object | `{}` | Additional SecurityPolicy spec applied to all HTTPRoute resources. |
| image.bazarr.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Bazarr container image. Default: `"IfNotPresent"`. |
| image.bazarr.registry | string | `""` | The registry where the Bazarr container image is hosted. Default: `"lscr.io"`. |
| image.bazarr.repository | string | `""` | The name of the repository that contains the Bazarr container image used. Default: `"linuxserver/bazarr"`. |
| image.bazarr.tag | string | `""` | The tag that specifies the version of the Bazarr container image used. Default: `"v1.6.2-ls374"`. |
| image.ersatztv.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the ErsatzTV container image. Default: `"IfNotPresent"`. |
| image.ersatztv.registry | string | `""` | The registry where the ErsatzTV container image is hosted. Default: `"docker.io"`. |
| image.ersatztv.repository | string | `""` | The name of the repository that contains the ErsatzTV container image used. Default: `"jasongdove/ersatztv"`. |
| image.ersatztv.tag | string | `""` | The tag that specifies the version of the ErsatzTV container image used. Default: `"v26.3.0"`. |
| image.flaresolverr.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the FlareSolverr container image. Default: `"IfNotPresent"`. |
| image.flaresolverr.registry | string | `""` | The registry where the FlareSolverr container image is hosted. Default: `"ghcr.io"`. |
| image.flaresolverr.repository | string | `""` | The name of the repository that contains the FlareSolverr container image used. Default: `"flaresolverr/flaresolverr"`. |
| image.flaresolverr.tag | string | `""` | The tag that specifies the version of the FlareSolverr container image used. Default: `"v3.4.6"`. |
| image.jackett.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Jackett container image. Default: `"IfNotPresent"`. |
| image.jackett.registry | string | `""` | The registry where the Jackett container image is hosted. Default: `"lscr.io"`. |
| image.jackett.repository | string | `""` | The name of the repository that contains the Jackett container image used. Default: `"linuxserver/jackett"`. |
| image.jackett.tag | string | `""` | The tag that specifies the version of the Jackett container image used. Default: `"v0.25.57-ls51"`. |
| image.jellyfin.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Jellyfin container image. Default: `"IfNotPresent"`. |
| image.jellyfin.registry | string | `""` | The registry where the Jellyfin container image is hosted. Default: `"lscr.io"`. |
| image.jellyfin.repository | string | `""` | The name of the repository that contains the Jellyfin container image used. Default: `"linuxserver/jellyfin"`. |
| image.jellyfin.tag | string | `""` | The tag that specifies the version of the Jellyfin container image used. Default: `"10.11.6ubu2404-ls23"`. |
| image.jellyplexWatched.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the JellyPlex-Watched container image. Default: `"IfNotPresent"`. |
| image.jellyplexWatched.registry | string | `""` | The registry where the JellyPlex-Watched container image is hosted. Default: `"ghcr.io"`. |
| image.jellyplexWatched.repository | string | `""` | The name of the repository that contains the JellyPlex-Watched container image used. Default: `"luigi311/jellyplex-watched"`. |
| image.jellyplexWatched.tag | string | `""` | The tag that specifies the version of the JellyPlex-Watched container image used. Default: `"8.5.1-alpine"`. |
| image.lidarr.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Lidarr container image. Default: `"IfNotPresent"`. |
| image.lidarr.registry | string | `""` | The registry where the Lidarr container image is hosted. Default: `"lscr.io"`. |
| image.lidarr.repository | string | `""` | The name of the repository that contains the Lidarr container image used. Default: `"linuxserver/lidarr"`. |
| image.lidarr.tag | string | `""` | The tag that specifies the version of the Lidarr container image used. Default: `"3.1.6.5079-ls50"`. |
| image.plex.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Plex container image. Default: `"IfNotPresent"`. |
| image.plex.registry | string | `""` | The registry where the Plex container image is hosted. Default: `"index.docker.io"`. |
| image.plex.repository | string | `""` | The name of the repository that contains the Plex container image used. Default: `"plexinc/pms-docker"`. |
| image.plex.tag | string | `""` | The tag that specifies the version of the Plex container image used. Default: `"1.43.0.10492-121068a07"`. |
| image.qbt.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the qBittorrent container image. Default: `"IfNotPresent"`. |
| image.qbt.registry | string | `""` | The registry where the qBittorrent container image is hosted. Default: `"lscr.io"`. |
| image.qbt.repository | string | `""` | The name of the repository that contains the qBittorrent container image used. Default: `"linuxserver/qbittorrent"`. |
| image.qbt.tag | string | `""` | The tag that specifies the version of the qBittorrent container image used. Default: `"5.1.4-r2-ls443"`. |
| image.radarr.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Radarr container image. Default: `"IfNotPresent"`. |
| image.radarr.registry | string | `""` | The registry where the Radarr container image is hosted. Default: `"lscr.io"`. |
| image.radarr.repository | string | `""` | The name of the repository that contains the Radarr container image used. Default: `"linuxserver/radarr"`. |
| image.radarr.tag | string | `""` | The tag that specifies the version of the Radarr container image used. Default: `"7.0.3.10918-ls329"`. |
| image.seerr.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Seerr container image. Default: `"IfNotPresent"`. |
| image.seerr.registry | string | `""` | The registry where the Seerr container image is hosted. Default: `"ghcr.io"`. |
| image.seerr.repository | string | `""` | The name of the repository that contains the Seerr container image used. Default: `"seerr-team/seerr"`. |
| image.seerr.tag | string | `""` | The tag that specifies the version of the Seerr container image used. Default: `"v3.5.1"`. |
| image.sonarr.pullPolicy | string | `""` | The policy that determines when Kubernetes should pull the Sonarr container image. Default: `"IfNotPresent"`. |
| image.sonarr.registry | string | `""` | The registry where the Sonarr container image is hosted. Default: `"lscr.io"`. |
| image.sonarr.repository | string | `""` | The name of the repository that contains the Sonarr container image used. Default: `"linuxserver/sonarr"`. |
| image.sonarr.tag | string | `""` | The tag that specifies the version of the Sonarr container image used. Default: `"4.0.20.3014-ls7"`. |
| imagePullSecrets | list | `[]` | Credentials used to securely authenticate and authorise the pulling of container images from private registries. |
| ingress.className | string | `""` | The class of the ingress controller that handles all Ingress resources. Default: `"nginx"`. |
| ingress.clusterIssuer | string | `""` | The name of the cluster issuer for all Ingress resources. Default: `"letsencrypt-dns-prod"`. |
| ingress.customAnnotations | list | `[]` | Additional configuration annotations applied to all Ingress resources. Items: `.prefix`, `.name`, `.value`. |
| ingress.enabled | bool | `false` | Specifies whether Ingress should be enabled for hosting Flex services. |
| jackett.autoUpdate | string | `""` | Specifies whether to allow Jackett to automatically update itself inside the container. Default: `"true"`. |
| jackett.containerSecurityContext | object | `{}` | Security context applied at the Jackett container level. |
| jackett.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Jackett container. Items: `.mountPath`, `.subPath`, `.config`. |
| jackett.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Jackett data storage. Default: `"${.Release.Name}-flex-jackett-data-pvc"`. |
| jackett.dataMountPath | string | `""` | The path where the data storage should be mounted on the Jackett container. |
| jackett.dataStorage | string | `""` | The amount of persistent storage allocated for the Jackett data storage. |
| jackett.domains | list | `[]` | The list of ingress domain configurations for the Jackett server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| jackett.enabled | bool | `true` | Specifies whether Jackett should be deployed or excluded in case an external Jackett server is used. |
| jackett.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| jackett.extraEnv | list | `[]` | Additional environment variables to be set on the Jackett container. |
| jackett.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Jackett container. |
| jackett.httpRoute | bool | `false` | Specifies whether the Jackett service should be served publicly using an HTTPRoute. |
| jackett.ingress | bool | `false` | Specifies whether the Jackett service should be served publicly using an Ingress. |
| jackett.runOpts | string | `""` | The additional arguments to be passed to Jackett. |
| jellyfin.containerSecurityContext | object | `{}` | Security context applied at the Jellyfin container level. |
| jellyfin.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Jellyfin container. Items: `.mountPath`, `.subPath`, `.config`. |
| jellyfin.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Jellyfin data storage. Default: `"${.Release.Name}-flex-jellyfin-data-pvc"`. |
| jellyfin.dataMountPath | string | `""` | The path where the data storage should be mounted on the Jellyfin container. |
| jellyfin.dataStorage | string | `""` | The amount of persistent storage allocated for the Jellyfin data storage. |
| jellyfin.domains | list | `[]` | The list of ingress domain configurations for the Jellyfin server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| jellyfin.enabled | bool | `false` | Specifies whether Jellyfin should be deployed or excluded in case an external Jellyfin server is used. |
| jellyfin.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| jellyfin.extraEnv | list | `[]` | Additional environment variables to be set on the Jellyfin container. |
| jellyfin.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Jellyfin container. |
| jellyfin.httpRoute | bool | `false` | Specifies whether the Jellyfin service should be served publicly using an HTTPRoute. |
| jellyfin.ingress | bool | `false` | Specifies whether the Jellyfin service should be served publicly using an Ingress. |
| jellyfin.publishedServerUrl | string | `""` | The address Jellyfin should respond with to clients that auto-discover it on the local network. |
| jellyplexWatched.blacklistLibraries | string | `""` | The libraries to exclude from synchronisation. |
| jellyplexWatched.blacklistLibraryTypes | string | `""` | The library types to exclude from synchronisation. |
| jellyplexWatched.blacklistUsers | string | `""` | The users to exclude from synchronisation. |
| jellyplexWatched.containerSecurityContext | object | `{}` | Security context applied at the JellyPlex-Watched container level. |
| jellyplexWatched.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the JellyPlex-Watched container. Items: `.mountPath`, `.subPath`, `.config`. |
| jellyplexWatched.dryRun | string | `""` | Specifies whether to simulate the synchronisation without making any changes. Default: `"False"`. |
| jellyplexWatched.enabled | bool | `false` | Specifies whether JellyPlex-Watched should be deployed or excluded in case an external JellyPlex-Watched server is used. |
| jellyplexWatched.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| jellyplexWatched.extraEnv | list | `[]` | Additional environment variables to be set on the JellyPlex-Watched container. |
| jellyplexWatched.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the JellyPlex-Watched container. |
| jellyplexWatched.frequency | string | `""` | The interval in seconds for syncing watch state between the Jellyfin or Plex servers. Default: `"3600"`. |
| jellyplexWatched.generateGUIDs | string | `""` | Specifies whether to identify available media files through GUID. Default: `"True"`. |
| jellyplexWatched.generateLocations | string | `""` | Specifies whether to identify available media files through file path. Default: `"True"`. |
| jellyplexWatched.jellyfin.servers | list | `[]` | List of Jellyfin servers to synchronise and their corresponding authentication configurations. Items: `.baseUrl`, `.token`. |
| jellyplexWatched.jellyfin.syncToPlex | string | `""` | Specifies whether watch state from Jellyfin should be synchronised to Plex. Default: `"True"`. |
| jellyplexWatched.libraries | list | `[]` | The list of media libraries for syncing between the Jellyfin or Plex servers. Items: `.source`, `.target`. |
| jellyplexWatched.logFile | string | `""` | The path of the file to write the logs to. |
| jellyplexWatched.logLevel | string | `""` | The verbosity level of the JellyPlex-Watched logs. Default: `"info"`. |
| jellyplexWatched.markFile | string | `""` | The path of the file to write the synchronised items to. |
| jellyplexWatched.maxThreads | string | `""` | The maximum number of threads used to process libraries and users. |
| jellyplexWatched.plex.servers | list | `[]` | List of Plex servers to synchronise and their corresponding authentication configurations. Items: `.baseUrl`, `.token`. |
| jellyplexWatched.plex.syncToJellyfin | string | `""` | Specifies whether watch state from Plex should be synchronised to Jellyfin. Default: `"True"`. |
| jellyplexWatched.requestTimeout | string | `""` | The number of seconds to wait for a response from a server before timing out. |
| jellyplexWatched.runOnce | string | `""` | Specifies whether to run the synchronisation once and then exit instead of running periodically. |
| jellyplexWatched.sslBypass | string | `""` | Specifies whether SSL certificate verification should be skipped. Default: `"False"`. |
| jellyplexWatched.users | list | `[]` | The list of user account pairs for syncing between the Jellyfin or Plex servers. Items: `.source`, `.target`. |
| jellyplexWatched.whitelistLibraries | string | `""` | The libraries to synchronise exclusively. |
| jellyplexWatched.whitelistLibraryTypes | string | `""` | The library types to synchronise exclusively. |
| jellyplexWatched.whitelistUsers | string | `""` | The users to synchronise exclusively. |
| lidarr.containerSecurityContext | object | `{}` | Security context applied at the Lidarr container level. |
| lidarr.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Lidarr container. Items: `.mountPath`, `.subPath`, `.config`. |
| lidarr.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Lidarr data storage. Default: `"${.Release.Name}-flex-lidarr-data-pvc"`. |
| lidarr.dataMountPath | string | `""` | The path where the data storage should be mounted on the Lidarr container. |
| lidarr.dataStorage | string | `""` | The amount of persistent storage allocated for the Lidarr data storage. |
| lidarr.domains | list | `[]` | The list of ingress domain configurations for the Lidarr server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| lidarr.enabled | bool | `false` | Specifies whether Lidarr should be deployed or excluded in case an external Lidarr server is used. |
| lidarr.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| lidarr.extraEnv | list | `[]` | Additional environment variables to be set on the Lidarr container. |
| lidarr.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Lidarr container. |
| lidarr.httpRoute | bool | `false` | Specifies whether the Lidarr service should be served publicly using an HTTPRoute. |
| lidarr.ingress | bool | `false` | Specifies whether the Lidarr service should be served publicly using an Ingress. |
| nodeSelector | object | `{}` | The node labels a node must have for Flex pods to be scheduled onto it. |
| plex.advertiseIp | string | `""` | The additional address on which Plex advertises that it can be found. |
| plex.allowedNetworks | string | `""` | The IP and netmask entries that are allowed to access Plex without authorisation. |
| plex.changeConfigDirOwnership | string | `""` | Specifies whether Plex should take ownership of the contents of its config directory on start. |
| plex.claim | string | `""` | The secret claim token used to claim ownership of the Plex server. |
| plex.containerSecurityContext | object | `{}` | Security context applied at the Plex container level. |
| plex.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Plex container. Items: `.mountPath`, `.subPath`, `.config`. |
| plex.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Plex data storage. Default: `"${.Release.Name}-flex-plex-data-pvc"`. |
| plex.dataMountPath | string | `""` | The path where the data storage should be mounted on the Plex container. |
| plex.dataStorage | string | `""` | The amount of persistent storage allocated for the Plex data storage. |
| plex.domains | list | `[]` | The list of ingress domain configurations for the Plex server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| plex.enabled | bool | `false` | Specifies whether Plex should be deployed or excluded in case an external Plex server is used. |
| plex.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| plex.extraEnv | list | `[]` | Additional environment variables to be set on the Plex container. |
| plex.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Plex container. |
| plex.httpRoute | bool | `false` | Specifies whether the Plex service should be served publicly using an HTTPRoute. |
| plex.ingress | bool | `false` | Specifies whether the Plex service should be served publicly using an Ingress. |
| podAnnotations | object | `{}` | Annotations to be applied to Flex pods. |
| podSecurityContext | object | `{}` | Security context applied at the pod level for Flex. Default: `{"fsGroup": "${.Values.global.gid}"}`. |
| probes.bazarr.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Bazarr container. |
| probes.bazarr.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Bazarr container health. |
| probes.bazarr.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Bazarr container. |
| probes.bazarr.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Bazarr container health. |
| probes.bazarr.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Bazarr container. |
| probes.bazarr.startup.spec | object | `{}` | The specification defining how the startup probe checks the Bazarr container health. |
| probes.ersatztv.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the ErsatzTV container. |
| probes.ersatztv.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the ErsatzTV container health. |
| probes.ersatztv.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the ErsatzTV container. |
| probes.ersatztv.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the ErsatzTV container health. |
| probes.ersatztv.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the ErsatzTV container. |
| probes.ersatztv.startup.spec | object | `{}` | The specification defining how the startup probe checks the ErsatzTV container health. |
| probes.flaresolverr.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the FlareSolverr container. |
| probes.flaresolverr.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the FlareSolverr container health. |
| probes.flaresolverr.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the FlareSolverr container. |
| probes.flaresolverr.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the FlareSolverr container health. |
| probes.flaresolverr.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the FlareSolverr container. |
| probes.flaresolverr.startup.spec | object | `{}` | The specification defining how the startup probe checks the FlareSolverr container health. |
| probes.jackett.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Jackett container. |
| probes.jackett.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Jackett container health. |
| probes.jackett.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Jackett container. |
| probes.jackett.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Jackett container health. |
| probes.jackett.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Jackett container. |
| probes.jackett.startup.spec | object | `{}` | The specification defining how the startup probe checks the Jackett container health. |
| probes.jellyfin.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Jellyfin container. |
| probes.jellyfin.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Jellyfin container health. |
| probes.jellyfin.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Jellyfin container. |
| probes.jellyfin.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Jellyfin container health. |
| probes.jellyfin.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Jellyfin container. |
| probes.jellyfin.startup.spec | object | `{}` | The specification defining how the startup probe checks the Jellyfin container health. |
| probes.lidarr.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Lidarr container. |
| probes.lidarr.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Lidarr container health. |
| probes.lidarr.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Lidarr container. |
| probes.lidarr.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Lidarr container health. |
| probes.lidarr.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Lidarr container. |
| probes.lidarr.startup.spec | object | `{}` | The specification defining how the startup probe checks the Lidarr container health. |
| probes.plex.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Plex container. |
| probes.plex.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Plex container health. |
| probes.plex.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Plex container. |
| probes.plex.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Plex container health. |
| probes.plex.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Plex container. |
| probes.plex.startup.spec | object | `{}` | The specification defining how the startup probe checks the Plex container health. |
| probes.qbt.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the qBittorrent container. |
| probes.qbt.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the qBittorrent container health. |
| probes.qbt.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the qBittorrent container. |
| probes.qbt.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the qBittorrent container health. |
| probes.qbt.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the qBittorrent container. |
| probes.qbt.startup.spec | object | `{}` | The specification defining how the startup probe checks the qBittorrent container health. |
| probes.radarr.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Radarr container. |
| probes.radarr.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Radarr container health. |
| probes.radarr.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Radarr container. |
| probes.radarr.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Radarr container health. |
| probes.radarr.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Radarr container. |
| probes.radarr.startup.spec | object | `{}` | The specification defining how the startup probe checks the Radarr container health. |
| probes.seerr.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Seerr container. |
| probes.seerr.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Seerr container health. |
| probes.seerr.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Seerr container. |
| probes.seerr.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Seerr container health. |
| probes.seerr.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Seerr container. |
| probes.seerr.startup.spec | object | `{}` | The specification defining how the startup probe checks the Seerr container health. |
| probes.sonarr.liveness.enabled | bool | `false` | Specifies whether to enable the liveness probe for the Sonarr container. |
| probes.sonarr.liveness.spec | object | `{}` | The specification defining how the liveness probe checks the Sonarr container health. |
| probes.sonarr.readiness.enabled | bool | `false` | Specifies whether to enable the readiness probe for the Sonarr container. |
| probes.sonarr.readiness.spec | object | `{}` | The specification defining how the readiness probe checks the Sonarr container health. |
| probes.sonarr.startup.enabled | bool | `false` | Specifies whether to enable the startup probe for the Sonarr container. |
| probes.sonarr.startup.spec | object | `{}` | The specification defining how the startup probe checks the Sonarr container health. |
| qbt.containerSecurityContext | object | `{}` | Security context applied at the qBittorrent container level. |
| qbt.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the qBittorrent container. Items: `.mountPath`, `.subPath`, `.config`. |
| qbt.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the qBittorrent data storage. Default: `"${.Release.Name}-flex-qbt-data-pvc"`. |
| qbt.dataMountPath | string | `""` | The path where the data storage should be mounted on the qBittorrent container. |
| qbt.dataStorage | string | `""` | The amount of persistent storage allocated for the qBittorrent data storage. |
| qbt.domains | list | `[]` | The list of ingress domain configurations for the qBittorrent server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| qbt.enabled | bool | `false` | Specifies whether qBittorrent should be deployed or excluded in case an external qBittorrent server is used. |
| qbt.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| qbt.extraEnv | list | `[]` | Additional environment variables to be set on the qBittorrent container. |
| qbt.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the qBittorrent container. |
| qbt.httpRoute | bool | `false` | Specifies whether the qBittorrent service should be served publicly using an HTTPRoute. |
| qbt.ingress | bool | `false` | Specifies whether the qBittorrent service should be served publicly using an Ingress. |
| qbt.torrentingPort | string | `""` | The port on which qBittorrent should listen for torrent connections. Default: `"6881"`. |
| qbt.webuiPort | string | `""` | The port on which the qBittorrent web UI should listen for connections. Default: `"8080"`. |
| radarr.containerSecurityContext | object | `{}` | Security context applied at the Radarr container level. |
| radarr.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Radarr container. Items: `.mountPath`, `.subPath`, `.config`. |
| radarr.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Radarr data storage. Default: `"${.Release.Name}-flex-radarr-data-pvc"`. |
| radarr.dataMountPath | string | `""` | The path where the data storage should be mounted on the Radarr container. |
| radarr.dataStorage | string | `""` | The amount of persistent storage allocated for the Radarr data storage. |
| radarr.domains | list | `[]` | The list of ingress domain configurations for the Radarr server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| radarr.enabled | bool | `true` | Specifies whether Radarr should be deployed or excluded in case an external Radarr server is used. |
| radarr.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| radarr.extraEnv | list | `[]` | Additional environment variables to be set on the Radarr container. |
| radarr.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Radarr container. |
| radarr.httpRoute | bool | `false` | Specifies whether the Radarr service should be served publicly using an HTTPRoute. |
| radarr.ingress | bool | `false` | Specifies whether the Radarr service should be served publicly using an Ingress. |
| replicaCount | string | `""` | The desired number of running replicas for Flex. Default: `"1"`. |
| resources.bazarr | object | `{}` | Bazarr container resources. |
| resources.ersatztv | object | `{}` | ErsatzTV container resources. |
| resources.flaresolverr | object | `{}` | FlareSolverr container resources. |
| resources.jackett | object | `{}` | Jackett container resources. |
| resources.jellyfin | object | `{}` | Jellyfin container resources. |
| resources.jellyplexWatched | object | `{}` | JellyPlex-Watched container resources. |
| resources.lidarr | object | `{}` | Lidarr container resources. |
| resources.plex | object | `{}` | Plex container resources. |
| resources.qbt | object | `{}` | qBittorrent container resources. |
| resources.radarr | object | `{}` | Radarr container resources. |
| resources.seerr | object | `{}` | Seerr container resources. |
| resources.sonarr | object | `{}` | Sonarr container resources. |
| seerr.apiKey | string | `""` | The API key used to authenticate requests to Seerr. |
| seerr.containerSecurityContext | object | `{}` | Security context applied at the Seerr container level. |
| seerr.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Seerr container. Items: `.mountPath`, `.subPath`, `.config`. |
| seerr.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Seerr data storage. Default: `"${.Release.Name}-flex-seerr-data-pvc"`. |
| seerr.dataMountPath | string | `""` | The path where the data storage should be mounted on the Seerr container. Default: `"/app/config"`. |
| seerr.dataStorage | string | `""` | The amount of persistent storage allocated for the Seerr data storage. |
| seerr.db.connectTimeout | string | `""` | The number of milliseconds to wait for a free connection from the pool before timing out. Default: `"30000"`. |
| seerr.db.host | string | `""` | The hostname or IP address of the Seerr database server. |
| seerr.db.logQueries | string | `""` | Specifies whether to log the database queries for debugging. |
| seerr.db.name | string | `""` | The name of the database being used by Seerr. Default: `"seerr"`. |
| seerr.db.password | string | `""` | The password associated with the Seerr database user. |
| seerr.db.poolSize | string | `""` | The number of connections to maintain in the database connection pool. Default: `"10"`. |
| seerr.db.port | string | `""` | The port number the Seerr database server is listening for connections. Default: `"5432"`. |
| seerr.db.type | string | `""` | The database engine or backend being used by Seerr. Default: `"sqlite"`. |
| seerr.db.useSsl | string | `""` | Specifies whether to use a secure TLS connection when connecting to the database. |
| seerr.db.user | string | `""` | The username or user account for accessing the Seerr database. |
| seerr.domains | list | `[]` | The list of ingress domain configurations for the Seerr server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| seerr.enabled | bool | `false` | Specifies whether Seerr should be deployed or excluded in case an external Seerr server is used. |
| seerr.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| seerr.extraEnv | list | `[]` | Additional environment variables to be set on the Seerr container. |
| seerr.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Seerr container. |
| seerr.host | string | `""` | The network interface that Seerr should listen on. |
| seerr.httpRoute | bool | `false` | Specifies whether the Seerr service should be served publicly using an HTTPRoute. |
| seerr.ingress | bool | `false` | Specifies whether the Seerr service should be served publicly using an Ingress. |
| seerr.logLevel | string | `""` | The verbosity level of the Seerr logs. Default: `"info"`. |
| seerr.port | string | `""` | The port on which Seerr should listen for connections. Default: `"5550"`. |
| service.bazarr.nodePort | string | `""` | The optional node port to expose for Bazarr when the service type is NodePort. |
| service.bazarr.port | string | `""` | The Bazarr port on which the Bazarr server should listen for connections. Default: `"6767"`. |
| service.ersatztv.nodePort | string | `""` | The optional node port to expose for ErsatzTV when the service type is NodePort. |
| service.ersatztv.port | string | `""` | The ErsatzTV port on which the ErsatzTV server should listen for connections. Default: `"8409"`. |
| service.flaresolverr.nodePort | string | `""` | The optional node port to expose for FlareSolverr when the service type is NodePort. |
| service.flaresolverr.port | string | `""` | The FlareSolverr port on which the FlareSolverr server should listen for connections. Default: `"8191"`. |
| service.jackett.nodePort | string | `""` | The optional node port to expose for Jackett when the service type is NodePort. |
| service.jackett.port | string | `""` | The Jackett port on which the Jackett server should listen for connections. Default: `"9117"`. |
| service.jellyfin.cd.nodePort | string | `""` | The optional node port to expose for Jellyfin client discovery when the service type is NodePort. |
| service.jellyfin.cd.port | string | `""` | The Jellyfin client discovery port on which the Jellyfin server should listen for connections. Default: `"1900"`. |
| service.jellyfin.sd.nodePort | string | `""` | The optional node port to expose for Jellyfin service discovery when the service type is NodePort. |
| service.jellyfin.sd.port | string | `""` | The Jellyfin service discovery port on which the Jellyfin server should listen for connections. Default: `"7359"`. |
| service.jellyfin.web.nodePort | string | `""` | The optional node port to expose for Jellyfin web when the service type is NodePort. |
| service.jellyfin.web.port | string | `""` | The Jellyfin web port on which the Jellyfin server should listen for connections. Default: `"8096"`. |
| service.lidarr.nodePort | string | `""` | The optional node port to expose for Lidarr when the service type is NodePort. |
| service.lidarr.port | string | `""` | The Lidarr port on which the Lidarr server should listen for connections. Default: `"8686"`. |
| service.plex.nodePort | string | `""` | The optional node port to expose for Plex when the service type is NodePort. |
| service.plex.port | string | `""` | The Plex port on which the Plex server should listen for connections. Default: `"32400"`. |
| service.qbt.torrent.nodePort | string | `""` | The optional node port to expose for qBittorrent torrent when the service type is NodePort. |
| service.qbt.torrent.port | string | `""` | The qBittorrent torrent port on which the qBittorrent server should listen for connections. Default: `"6881"`. |
| service.qbt.web.nodePort | string | `""` | The optional node port to expose for qBittorrent web when the service type is NodePort. |
| service.qbt.web.port | string | `""` | The qBittorrent web port on which the qBittorrent server should listen for connections. Default: `"8080"`. |
| service.radarr.nodePort | string | `""` | The optional node port to expose for Radarr when the service type is NodePort. |
| service.radarr.port | string | `""` | The Radarr port on which the Radarr server should listen for connections. Default: `"7878"`. |
| service.seerr.nodePort | string | `""` | The optional node port to expose for Seerr when the service type is NodePort. |
| service.seerr.port | string | `""` | The Seerr port on which the Seerr server should listen for connections. Default: `"5550"`. |
| service.sonarr.nodePort | string | `""` | The optional node port to expose for Sonarr when the service type is NodePort. |
| service.sonarr.port | string | `""` | The Sonarr port on which the Sonarr server should listen for connections. Default: `"8989"`. |
| service.type | string | `""` | The type of service used to expose Flex services. Default: `"ClusterIP"`. |
| serviceAccount.annotations | object | `{}` | Annotations to be applied to the created service account. |
| serviceAccount.create | bool | `false` | Specifies whether a service account should be created for Flex. |
| serviceAccount.name | string | `""` | The name of the service account used by Flex pods. Default: `"${.Release.Name}-flex"`. |
| smb.accessMode | string | `""` | The access mode defining how the SMB share storage can be mounted. Default: `"ReadWriteMany"`. |
| smb.enabled | bool | `false` | Specifies whether to enable persistent storage to be provisioned in the form of an SMB share. |
| smb.mountOptions | list | `[]` | The additional mount options used to mount the SMB share volume. |
| smb.pvStorage | string | `""` | The amount of persistent storage available on the SMB share volume. Default: `"100Gi"`. |
| smb.pvcStorage | string | `""` | The amount of persistent storage allocated for the SMB share storage. Default: `"1Gi"`. |
| smb.secretName | string | `""` | The name of the existing secret containing the credentials used to authenticate with the SMB share. Default: `"smbcreds"`. |
| smb.secretNamespace | string | `""` | The namespace where the secret containing the credentials used to authenticate with the SMB share is located. Default: `"default"`. |
| smb.share | string | `""` | The SMB share address and name to mount as a persistent volume. |
| smb.storageClassName | string | `""` | The storage class name used for dynamically provisioning a persistent volume for the SMB share storage. Default: `"smb"`. |
| sonarr.containerSecurityContext | object | `{}` | Security context applied at the Sonarr container level. |
| sonarr.customConfigs | list | `[]` | Optional custom configurations to be mounted as a file inside the Sonarr container. Items: `.mountPath`, `.subPath`, `.config`. |
| sonarr.dataClaimName | string | `""` | The name of the PersistentVolumeClaim used for the Sonarr data storage. Default: `"${.Release.Name}-flex-sonarr-data-pvc"`. |
| sonarr.dataMountPath | string | `""` | The path where the data storage should be mounted on the Sonarr container. |
| sonarr.dataStorage | string | `""` | The amount of persistent storage allocated for the Sonarr data storage. |
| sonarr.domains | list | `[]` | The list of ingress domain configurations for the Sonarr server. Items: `.name`, `.tls`, `.tlsSecretName`, `.customAnnotations`, `.backendTrafficPolicy`, `.securityPolicy`, `.extraHostnames`, `.extraRules`, `.extraRoutes`. |
| sonarr.enabled | bool | `true` | Specifies whether Sonarr should be deployed or excluded in case an external Sonarr server is used. |
| sonarr.existingSecret | string | `""` | The name of an existing Secret to load sensitive environment variables from. |
| sonarr.extraEnv | list | `[]` | Additional environment variables to be set on the Sonarr container. |
| sonarr.extraVolumeMounts | list | `[]` | Additional volume mounts to be added to the Sonarr container. |
| sonarr.httpRoute | bool | `false` | Specifies whether the Sonarr service should be served publicly using an HTTPRoute. |
| sonarr.ingress | bool | `false` | Specifies whether the Sonarr service should be served publicly using an Ingress. |
| storage.data.accessMode | string | `""` | The access mode defining how the data storage can be mounted. Default: `"ReadWriteOnce"`. |
| storage.data.enabled | bool | `true` | Specifies whether persistent storage should be provisioned for data storage. |
| storage.data.mountPath | string | `""` | The default path where the data storage should be mounted on the container. Default: `"/config"`. |
| storage.data.storage | string | `""` | The default amount of persistent storage allocated for each data storage. Default: `"1Gi"`. |
| storage.data.storageClassName | string | `""` | The storage class name used for dynamically provisioning a persistent volume for the data storage. Default: `"longhorn"`. |
| storage.data.subPath | string | `""` | The subpath within the data storage to mount to the container. Leave empty if not required. |
| storage.downloads.accessMode | string | `""` | The access mode defining how the downloads storage can be mounted. Default: `"ReadWriteMany"`. |
| storage.downloads.enabled | bool | `false` | Specifies whether persistent storage should be provisioned for downloads storage. |
| storage.downloads.mountPath | string | `""` | The path where the downloads storage should be mounted on the container. Default: `"/downloads"`. |
| storage.downloads.smb | bool | `false` | Specifies whether to use an SMB share for the downloads storage. |
| storage.downloads.storage | string | `""` | The amount of persistent storage allocated for the downloads storage. Default: `"1Gi"`. |
| storage.downloads.storageClassName | string | `""` | The storage class name used for dynamically provisioning a persistent volume for the downloads storage. Default: `"longhorn"`. |
| storage.downloads.subPath | string | `""` | The subpath within the downloads storage to mount to the container. Leave empty if not required. |
| storage.global.accessMode | string | `""` | The access mode defining how the global storage can be mounted. Default: `"ReadWriteMany"`. |
| storage.global.enabled | bool | `true` | Specifies whether persistent storage should be provisioned for global storage. This storage will override the downloads and media storage. |
| storage.global.mountPath | string | `""` | The path where the global storage should be mounted on the container. Default: `"/flex"`. |
| storage.global.smb | bool | `false` | Specifies whether to use an SMB share for the global storage. |
| storage.global.storage | string | `""` | The amount of persistent storage allocated for the global storage. Default: `"1Gi"`. |
| storage.global.storageClassName | string | `""` | The storage class name used for dynamically provisioning a persistent volume for the global storage. Default: `"longhorn"`. |
| storage.global.subPath | string | `""` | The subpath within the global storage to mount to the container. Leave empty if not required. |
| storage.media.accessMode | string | `""` | The access mode defining how the media storage can be mounted. Default: `"ReadWriteMany"`. |
| storage.media.enabled | bool | `false` | Specifies whether persistent storage should be provisioned for media storage. |
| storage.media.mountPath | string | `""` | The path where the media storage should be mounted on the container. Default: `"/data"`. |
| storage.media.smb | bool | `false` | Specifies whether to use an SMB share for the media storage. |
| storage.media.storage | string | `""` | The amount of persistent storage allocated for the media storage. Default: `"1Gi"`. |
| storage.media.storageClassName | string | `""` | The storage class name used for dynamically provisioning a persistent volume for the media storage. Default: `"longhorn"`. |
| storage.media.subPath | string | `""` | The subpath within the media storage to mount to the container. Leave empty if not required. |
| tolerations | list | `[]` | The tolerations that allow Flex pods to be scheduled onto tainted nodes. |
| updateStrategy | object | `{}` | The update strategy used to replace existing pods with new ones. |
