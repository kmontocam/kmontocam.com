def defaultRevision = '7a7d3665ee82b099687066db9d6aceb189f87411'

properties([
    buildDiscarder(logRotator(numToKeepStr: '5', artifactNumToKeepStr: '2')),
    parameters([
        string(name: 'GIT_REF', defaultValue: defaultRevision,
               description: 'Published kmontocam.com revision to build')
    ])
])

timeout(time: 10, unit: 'MINUTES') {
    podTemplate(
        inheritFrom: 'default',
        workspaceVolume: emptyDirWorkspaceVolume(memory: true, sizeLimit: '768Mi'),
        yaml: '''
apiVersion: v1
kind: Pod
spec:
  containers:
    - name: node
      image: docker.io/library/node:22-bookworm-slim@sha256:f4e1c2b3f87c1fb0b5f1799f6b59dab1a847c6ad300d9476b2ccf2b7ae3b4313
      command: ["sleep", "infinity"]
      env:
        - name: HOME
          value: /home/node
      resources:
        requests:
          cpu: 250m
          memory: 512Mi
        limits:
          cpu: "2"
          memory: 1536Mi
          ephemeral-storage: 2Gi
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        runAsGroup: 1000
        allowPrivilegeEscalation: false
        capabilities:
          drop: ["ALL"]
''') {
        node(POD_LABEL) {
            stage('Checkout') {
                checkout scmGit(
                    branches: [[name: params.GIT_REF?.trim() ?: defaultRevision]],
                    userRemoteConfigs: [[url: 'https://github.com/kmontocam/kmontocam.com.git']]
                )
            }

            stage('Build website') {
                container('node') {
                    dir('apps/web') {
                        sh '''
                            set -eu
                            test "$(uname -m)" = aarch64
                            export npm_config_cache="$WORKSPACE/.npm-cache"
                            npm exec --yes --package=pnpm@10.34.9 -- pnpm install --frozen-lockfile --store-dir "$WORKSPACE/.pnpm-store"
                            npm exec --yes --package=pnpm@10.34.9 -- pnpm build
                            test -s dist/index.html
                        '''
                    }
                }
                archiveArtifacts artifacts: 'apps/web/dist/**'
            }
        }
    }
}
