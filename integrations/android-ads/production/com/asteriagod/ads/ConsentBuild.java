package com.asteriagod.ads;

import android.app.Activity;
import com.google.android.ump.ConsentRequestParameters;

final class ConsentBuild {
    static ConsentRequestParameters parameters(Activity activity) {
        return new ConsentRequestParameters.Builder().build();
    }

    static void event(Activity activity, String event) {
        // Diagnostic events are emitted only by the QA implementation.
    }
}
