#!/bin/bash
set -e
flutter create --platforms=android --org com.example --project-name gamepulse .
echo "sdk.dir=${ANDROID_HOME}" > android/local.properties
sed -i 's/minSdkVersion = flutter.minSdkVersion/minSdkVersion = 23/' android/app/build.gradle
