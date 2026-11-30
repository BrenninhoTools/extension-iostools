#import "IOSToolsInternal.h"
#import <CoreMotion/CoreMotion.h>

enum
{
	IOSTOOLS_MOTION_ACCELEROMETER = 0,
	IOSTOOLS_MOTION_GYROSCOPE = 1,
	IOSTOOLS_MOTION_MAGNETOMETER = 2,
	IOSTOOLS_MOTION_DEVICE = 3,
	IOSTOOLS_MOTION_ALTIMETER = 4
};

static CMMotionManager *iostools_motion_manager = nil;
static CMAltimeter *iostools_altimeter = nil;
static NSOperationQueue *iostools_motion_queue = nil;
static double iostools_motion_values[5][13];
static double iostools_shake_threshold = 0;
static double iostools_shake_last = 0;
static bool iostools_shake_owns_accelerometer = false;

static CMMotionManager *iostools_manager(void)
{
	if (iostools_motion_manager == nil)
	{
		iostools_motion_manager = [[CMMotionManager alloc] init];
		iostools_motion_queue = [[NSOperationQueue alloc] init];
		iostools_motion_queue.maxConcurrentOperationCount = 1;
	}

	return iostools_motion_manager;
}

static void iostools_store(int sensor, double x, double y, double z)
{
	iostools_motion_values[sensor][0] = x;
	iostools_motion_values[sensor][1] = y;
	iostools_motion_values[sensor][2] = z;
}

static void iostools_check_shake(double x, double y, double z)
{
	if (iostools_shake_threshold <= 0)
		return;

	double force = sqrt(x * x + y * y + z * z);
	double now = [[NSProcessInfo processInfo] systemUptime];

	if (force < iostools_shake_threshold || now - iostools_shake_last < 0.5)
		return;

	iostools_shake_last = now;
	iostools_emit(@"shake", @{@"force": @(force)});
}

static void iostools_start_accelerometer(double interval)
{
	CMMotionManager *manager = iostools_manager();

	if (!manager.accelerometerAvailable)
		return;

	manager.accelerometerUpdateInterval = interval;

	if (manager.accelerometerActive)
		return;

	[manager startAccelerometerUpdatesToQueue:iostools_motion_queue withHandler:^(CMAccelerometerData *data, NSError *error) {
		if (data == nil)
			return;

		iostools_store(IOSTOOLS_MOTION_ACCELEROMETER, data.acceleration.x, data.acceleration.y, data.acceleration.z);
		iostools_check_shake(data.acceleration.x, data.acceleration.y, data.acceleration.z);
	}];
}

bool iostools_motion_available(int sensor)
{
	CMMotionManager *manager = iostools_manager();

	switch (sensor)
	{
		case IOSTOOLS_MOTION_ACCELEROMETER:
			return manager.accelerometerAvailable;
		case IOSTOOLS_MOTION_GYROSCOPE:
			return manager.gyroAvailable;
		case IOSTOOLS_MOTION_MAGNETOMETER:
			return manager.magnetometerAvailable;
		case IOSTOOLS_MOTION_DEVICE:
			return manager.deviceMotionAvailable;
		case IOSTOOLS_MOTION_ALTIMETER:
			return [CMAltimeter isRelativeAltitudeAvailable];
		default:
			return false;
	}
}

bool iostools_motion_active(int sensor)
{
	CMMotionManager *manager = iostools_manager();

	switch (sensor)
	{
		case IOSTOOLS_MOTION_ACCELEROMETER:
			return manager.accelerometerActive;
		case IOSTOOLS_MOTION_GYROSCOPE:
			return manager.gyroActive;
		case IOSTOOLS_MOTION_MAGNETOMETER:
			return manager.magnetometerActive;
		case IOSTOOLS_MOTION_DEVICE:
			return manager.deviceMotionActive;
		case IOSTOOLS_MOTION_ALTIMETER:
			return iostools_altimeter != nil;
		default:
			return false;
	}
}

void iostools_motion_start(int sensor, double interval)
{
	CMMotionManager *manager = iostools_manager();
	double safeInterval = interval > 0 ? interval : 1.0 / 60.0;

	switch (sensor)
	{
		case IOSTOOLS_MOTION_ACCELEROMETER:
			iostools_shake_owns_accelerometer = false;
			iostools_start_accelerometer(safeInterval);
			break;
		case IOSTOOLS_MOTION_GYROSCOPE:
			if (!manager.gyroAvailable || manager.gyroActive)
				break;

			manager.gyroUpdateInterval = safeInterval;
			[manager startGyroUpdatesToQueue:iostools_motion_queue withHandler:^(CMGyroData *data, NSError *error) {
				if (data != nil)
					iostools_store(IOSTOOLS_MOTION_GYROSCOPE, data.rotationRate.x, data.rotationRate.y, data.rotationRate.z);
			}];
			break;
		case IOSTOOLS_MOTION_MAGNETOMETER:
			if (!manager.magnetometerAvailable || manager.magnetometerActive)
				break;

			manager.magnetometerUpdateInterval = safeInterval;
			[manager startMagnetometerUpdatesToQueue:iostools_motion_queue withHandler:^(CMMagnetometerData *data, NSError *error) {
				if (data != nil)
					iostools_store(IOSTOOLS_MOTION_MAGNETOMETER, data.magneticField.x, data.magneticField.y, data.magneticField.z);
			}];
			break;
		case IOSTOOLS_MOTION_DEVICE:
			if (!manager.deviceMotionAvailable || manager.deviceMotionActive)
				break;

			manager.deviceMotionUpdateInterval = safeInterval;
			[manager startDeviceMotionUpdatesToQueue:iostools_motion_queue withHandler:^(CMDeviceMotion *motion, NSError *error) {
				if (motion == nil)
					return;

				double *values = iostools_motion_values[IOSTOOLS_MOTION_DEVICE];
				values[0] = motion.attitude.roll;
				values[1] = motion.attitude.pitch;
				values[2] = motion.attitude.yaw;
				values[3] = motion.gravity.x;
				values[4] = motion.gravity.y;
				values[5] = motion.gravity.z;
				values[6] = motion.userAcceleration.x;
				values[7] = motion.userAcceleration.y;
				values[8] = motion.userAcceleration.z;
				values[9] = motion.rotationRate.x;
				values[10] = motion.rotationRate.y;
				values[11] = motion.rotationRate.z;

				if (@available(iOS 11.0, *))
					values[12] = motion.heading;
			}];
			break;
		case IOSTOOLS_MOTION_ALTIMETER:
			if (![CMAltimeter isRelativeAltitudeAvailable] || iostools_altimeter != nil)
				break;

			iostools_altimeter = [[CMAltimeter alloc] init];
			[iostools_altimeter startRelativeAltitudeUpdatesToQueue:iostools_motion_queue withHandler:^(CMAltitudeData *data, NSError *error) {
				if (data != nil)
					iostools_store(IOSTOOLS_MOTION_ALTIMETER, data.relativeAltitude.doubleValue, data.pressure.doubleValue, 0);
			}];
			break;
		default:
			break;
	}
}

void iostools_motion_stop(int sensor)
{
	CMMotionManager *manager = iostools_manager();

	switch (sensor)
	{
		case IOSTOOLS_MOTION_ACCELEROMETER:
			if (iostools_shake_threshold > 0)
				iostools_shake_owns_accelerometer = true;
			else
				[manager stopAccelerometerUpdates];
			break;
		case IOSTOOLS_MOTION_GYROSCOPE:
			[manager stopGyroUpdates];
			break;
		case IOSTOOLS_MOTION_MAGNETOMETER:
			[manager stopMagnetometerUpdates];
			break;
		case IOSTOOLS_MOTION_DEVICE:
			[manager stopDeviceMotionUpdates];
			break;
		case IOSTOOLS_MOTION_ALTIMETER:
			[iostools_altimeter stopRelativeAltitudeUpdates];
			iostools_altimeter = nil;
			break;
		default:
			break;
	}
}

double iostools_motion_value(int sensor, int index)
{
	if (sensor < 0 || sensor > IOSTOOLS_MOTION_ALTIMETER || index < 0 || index > 12)
		return 0;

	return iostools_motion_values[sensor][index];
}

void iostools_motion_set_shake_detection(bool enabled, double threshold)
{
	CMMotionManager *manager = iostools_manager();

	if (enabled)
	{
		iostools_shake_threshold = threshold > 0 ? threshold : 2.2;

		if (!manager.accelerometerActive)
		{
			iostools_shake_owns_accelerometer = true;
			iostools_start_accelerometer(1.0 / 30.0);
		}
		return;
	}

	iostools_shake_threshold = 0;

	if (iostools_shake_owns_accelerometer)
	{
		iostools_shake_owns_accelerometer = false;
		[manager stopAccelerometerUpdates];
	}
}

void iostools_motion_stop_all(void)
{
	iostools_shake_threshold = 0;
	iostools_shake_owns_accelerometer = false;

	for (int sensor = 0; sensor <= IOSTOOLS_MOTION_ALTIMETER; sensor++)
		iostools_motion_stop(sensor);
}
