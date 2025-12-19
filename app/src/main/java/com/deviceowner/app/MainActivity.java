package com.deviceowner.app;

import android.app.admin.DevicePolicyManager;
import android.content.ComponentName;
import android.content.Context;
import android.os.Build;
import android.os.Bundle;
import android.widget.Button;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

/**
 * Main Activity for Device Owner App
 * Provides UI for device management features
 */
public class MainActivity extends AppCompatActivity {
    private DevicePolicyManager devicePolicyManager;
    private ComponentName adminComponent;
    private TextView statusText;
    private TextView deviceInfoText;
    private Button lockDeviceButton;
    private Button rebootButton;
    private Button toggleCameraButton;
    private Button clearAppDataButton;
    private boolean isCameraDisabled = false;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        // Initialize Device Policy Manager
        devicePolicyManager = (DevicePolicyManager) getSystemService(Context.DEVICE_POLICY_SERVICE);
        adminComponent = new ComponentName(this, MyDeviceAdminReceiver.class);

        // Initialize UI components
        initializeViews();

        // Update status
        updateDeviceOwnerStatus();
        updateDeviceInfo();

        // Set up button listeners
        setupButtonListeners();
    }

    private void initializeViews() {
        statusText = findViewById(R.id.statusText);
        deviceInfoText = findViewById(R.id.deviceInfoText);
        lockDeviceButton = findViewById(R.id.lockDeviceButton);
        rebootButton = findViewById(R.id.rebootButton);
        toggleCameraButton = findViewById(R.id.toggleCameraButton);
        clearAppDataButton = findViewById(R.id.clearAppDataButton);
    }

    private void updateDeviceOwnerStatus() {
        boolean isDeviceOwner = devicePolicyManager.isDeviceOwnerApp(getPackageName());

        if (isDeviceOwner) {
            statusText.setText(R.string.is_device_owner);
            statusText.setTextColor(getColor(R.color.success_green));
            enableManagementButtons(true);
        } else {
            statusText.setText(R.string.not_device_owner);
            statusText.setTextColor(getColor(R.color.error_red));
            enableManagementButtons(false);
        }
    }

    private void updateDeviceInfo() {
        StringBuilder info = new StringBuilder();

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            String serialNumber = devicePolicyManager.isDeviceOwnerApp(getPackageName())
                    ? Build.getSerial()
                    : "N/A (Not Device Owner)";
            info.append(getString(R.string.serial_number)).append(" ").append(serialNumber).append("\n");
        }

        info.append(getString(R.string.model)).append(" ").append(Build.MODEL).append("\n");
        info.append(getString(R.string.android_version)).append(" ").append(Build.VERSION.RELEASE);

        deviceInfoText.setText(info.toString());
    }

    private void enableManagementButtons(boolean enabled) {
        lockDeviceButton.setEnabled(enabled);
        rebootButton.setEnabled(enabled);
        toggleCameraButton.setEnabled(enabled);
        clearAppDataButton.setEnabled(enabled);
    }

    private void setupButtonListeners() {
        lockDeviceButton.setOnClickListener(v -> lockDevice());
        rebootButton.setOnClickListener(v -> rebootDevice());
        toggleCameraButton.setOnClickListener(v -> toggleCamera());
        clearAppDataButton.setOnClickListener(v -> clearAppData());
    }

    private void lockDevice() {
        if (!isDeviceOwner())
            return;

        try {
            devicePolicyManager.lockNow();
            Toast.makeText(this, R.string.device_locked, Toast.LENGTH_SHORT).show();
        } catch (Exception e) {
            showError("Failed to lock device: " + e.getMessage());
        }
    }

    private void rebootDevice() {
        if (!isDeviceOwner())
            return;

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                devicePolicyManager.reboot(adminComponent);
                Toast.makeText(this, R.string.device_rebooting, Toast.LENGTH_SHORT).show();
            } else {
                showError("Reboot requires Android 7.0+");
            }
        } catch (Exception e) {
            showError("Failed to reboot: " + e.getMessage());
        }
    }

    private void toggleCamera() {
        if (!isDeviceOwner())
            return;

        try {
            isCameraDisabled = !isCameraDisabled;
            devicePolicyManager.setCameraDisabled(adminComponent, isCameraDisabled);

            if (isCameraDisabled) {
                toggleCameraButton.setText(R.string.enable_camera);
                Toast.makeText(this, R.string.camera_disabled, Toast.LENGTH_SHORT).show();
            } else {
                toggleCameraButton.setText(R.string.disable_camera);
                Toast.makeText(this, R.string.camera_enabled, Toast.LENGTH_SHORT).show();
            }
        } catch (Exception e) {
            showError("Failed to toggle camera: " + e.getMessage());
        }
    }

    private void clearAppData() {
        if (!isDeviceOwner())
            return;

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                // Clear app data for a specific package
                // Note: This is just a demonstration - you'd need to specify a package
                Toast.makeText(this, "Clear app data feature - select an app to clear",
                        Toast.LENGTH_LONG).show();
            } else {
                showError("Clear app data requires Android 9.0+");
            }
        } catch (Exception e) {
            showError("Failed to clear app data: " + e.getMessage());
        }
    }

    private boolean isDeviceOwner() {
        boolean isOwner = devicePolicyManager.isDeviceOwnerApp(getPackageName());
        if (!isOwner) {
            showError(getString(R.string.error_not_device_owner));
        }
        return isOwner;
    }

    private void showError(String message) {
        Toast.makeText(this, message, Toast.LENGTH_LONG).show();
    }

    @Override
    protected void onResume() {
        super.onResume();
        updateDeviceOwnerStatus();

        // Update camera button state
        if (devicePolicyManager.isDeviceOwnerApp(getPackageName())) {
            isCameraDisabled = devicePolicyManager.getCameraDisabled(adminComponent);
            toggleCameraButton.setText(isCameraDisabled ? R.string.enable_camera : R.string.disable_camera);
        }
    }
}
