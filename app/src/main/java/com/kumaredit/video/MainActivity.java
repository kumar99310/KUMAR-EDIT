package com.kumaredit.video;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

public class MainActivity extends Activity {

    LinearLayout root;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(24, 35, 24, 24);
        root.setBackgroundColor(Color.rgb(13, 15, 30));

        TextView title = new TextView(this);
        title.setText("KUMAR EDIT");
        title.setTextColor(Color.WHITE);
        title.setTextSize(30);
        title.setTypeface(null, Typeface.BOLD);
        root.addView(title);

        TextView subtitle = new TextView(this);
        subtitle.setText("AI VIDEO STUDIO");
        subtitle.setTextColor(Color.rgb(160, 120, 255));
        subtitle.setTextSize(16);
        root.addView(subtitle);

        addSpace(30);
        addHeading("CREATE YOUR VIDEO");

        addButton("AI VIDEO GENERATOR", "AI Video Generator");
        addButton("TEXT TO VIDEO", "Text to Video");
        addButton("IMAGE TO VIDEO", "Image to Video");
        addButton("MANUAL VIDEO EDITOR", "Manual Video Editor");

        addSpace(25);
        addHeading("YOUR WORKSPACE");

        addButton("MY PROJECTS", "My Projects");
        addButton("VIDEO EXPORT", "Video Export");

        setContentView(root);
    }

    void addHeading(String text) {
        TextView view = new TextView(this);
        view.setText(text);
        view.setTextColor(Color.LTGRAY);
        view.setTextSize(13);
        view.setPadding(0, 8, 0, 12);
        root.addView(view);
    }

    void addButton(String label, String message) {
        TextView button = new TextView(this);
        button.setText(label);
        button.setTextColor(Color.WHITE);
        button.setTextSize(15);
        button.setTypeface(null, Typeface.BOLD);
        button.setGravity(Gravity.CENTER_VERTICAL);
        button.setPadding(20, 18, 20, 18);
        button.setBackgroundColor(Color.rgb(48, 45, 85));

        LinearLayout.LayoutParams params =
            new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            );

        params.setMargins(0, 6, 0, 6);
        root.addView(button, params);

        button.setOnClickListener(v ->
            Toast.makeText(this, message + " module coming soon",
                Toast.LENGTH_SHORT).show()
        );
    }

    void addSpace(int height) {
        View space = new View(this);
        root.addView(space,
            new LinearLayout.LayoutParams(1, height));
    }
}
