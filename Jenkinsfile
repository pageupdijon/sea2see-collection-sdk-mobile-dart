def GRADLE_BUILD
// test webhook
// Load Jenkins shared library 
@Library('utils') _

pipeline {
	
    // Run in a docker container with Android SDK installed
    agent { label 'flutter-3.24.3' }

    environment {
        SHORT_COMMIT = GIT_COMMIT.substring(0, 8)
        GIT_USER = getUserCommit()
    }

    options {
        // Number of build to keep for each branch
        buildDiscarder(logRotator(numToKeepStr: '10'))
        // Concurrent builds are not allowed on the same branch, only one build at the same time
        disableConcurrentBuilds()
    }

    stages {
        stage('Init') {
            steps {
                loadEnv project: 'sea2see-collection-sdk-mobile-dart', platform: 'flutter'
                sh'''
                # Set token for accessing Jfrog
                set +x
                echo $JFROG_FLUTTER_TOKEN | dart pub token add "https://pageup.jfrog.io/artifactory/api/pub/flutter-local"
                set -x
                dart pub token list
		        '''
            }
        }

        stage('DeliveryRelease') {
            when {
                anyOf {
                    branch 'main'
                }
            }

            steps {
                sh'''
                    # Activate melos
                    export PATH="$PATH":"$HOME/.pub-cache/bin"
                    dart pub global activate melos
                    # Execute melos publish
                    melos run publish
                '''
            }
        }

    }
}