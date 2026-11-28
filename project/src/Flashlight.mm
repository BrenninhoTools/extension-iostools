#import "IOSToolsInternal.h"
#import <AVFoundation/AVFoundation.h>

static AVCaptureDevice *iostools_torch_device(void)
{
	AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
	return (device != nil && device.hasTorch) ? device : nil;
}

bool iostools_flashlight_available(void)
{
	AVCaptureDevice *device = iostools_torch_device();
	return device != nil && device.isTorchAvailable;
}

bool iostools_flashlight_is_on(void)
{
	AVCaptureDevice *device = iostools_torch_device();
	return device != nil && device.torchActive;
}

double iostools_flashlight_level(void)
{
	AVCaptureDevice *device = iostools_torch_device();
	return device == nil ? 0 : device.torchLevel;
}

bool iostools_flashlight_set(bool enabled, double level)
{
	AVCaptureDevice *device = iostools_torch_device();

	if (device == nil || !device.isTorchAvailable)
		return false;

	NSError *error = nil;

	if (![device lockForConfiguration:&error])
		return false;

	bool success = true;

	if (enabled)
	{
		float value = (float)fmin(fmax(level, 0.01), 1.0);
		success = [device setTorchModeOnWithLevel:value error:&error];
	}
	else
	{
		device.torchMode = AVCaptureTorchModeOff;
	}

	[device unlockForConfiguration];
	return success;
}
