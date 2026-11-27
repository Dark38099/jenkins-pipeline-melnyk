pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        LAB_IMAGE = "lab11-melnyk:${BUILD_NUMBER}"
    }

    stages {
        stage('Build') {
            steps {
                sh 'docker build -t "$LAB_IMAGE" .'
            }
        }

        stage('Test') {
            steps {
                sh '''
                    body=$(docker run --rm --entrypoint cat "$LAB_IMAGE" /www/index.html)
                    test "$body" = 'Hello from Dockerfile'
                    echo 'Tests passed!'
                '''
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    container=$(docker run --rm -d "$LAB_IMAGE")
                    trap 'docker stop "$container" >/dev/null 2>&1 || true' EXIT

                    for attempt in 1 2 3 4 5; do
                        if body=$(docker exec "$container" wget -qO- http://127.0.0.1:8080/) &&
                           test "$body" = 'Hello from Dockerfile'; then
                            echo "Test deployment returned: $body"
                            exit 0
                        fi
                        sleep 1
                    done
                    exit 1
                '''

                withCredentials([usernamePassword(credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKERHUB_USER', passwordVariable: 'DOCKERHUB_TOKEN')]) {
                    sh '''
                        set +x
                        export DOCKER_CONFIG="$(mktemp -d)"
                        trap 'rm -rf -- "$DOCKER_CONFIG"' EXIT
                        target="docker.io/$DOCKERHUB_USER/melnykapp:latest"

                        printf '%s' "$DOCKERHUB_TOKEN" | docker login docker.io \
                            --username "$DOCKERHUB_USER" --password-stdin
                        docker tag "$LAB_IMAGE" "$target"
                        docker push "$target"
                        echo "Published $target"
                    '''
                }
            }
        }
    }
}
