package com.deflight.lightstudio;

/** How this build of the app is installed. build.sh sets NEMESIS_ONLY for the NEMESIS-only package. */
final class Route {
    private Route() {}

    /** true: the NEMESIS-only package. The app never contacts HMG-API; its engine reads the app's own settings file. */
    static final boolean NEMESIS_ONLY = false;
}
