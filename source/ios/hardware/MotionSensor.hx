package ios.hardware;

enum abstract MotionSensor(Int) from Int to Int
{
	var ACCELEROMETER = 0;
	var GYROSCOPE = 1;
	var MAGNETOMETER = 2;
	var DEVICE_MOTION = 3;
	var ALTIMETER = 4;
}
