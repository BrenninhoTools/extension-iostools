package ios.hardware;

#if ios
import ios.internal.Native;

class Motion
{
	public static var roll(get, never):Float;
	public static var pitch(get, never):Float;
	public static var yaw(get, never):Float;
	public static var heading(get, never):Float;
	public static var relativeAltitude(get, never):Float;
	public static var pressure(get, never):Float;

	public static function isAvailable(sensor:MotionSensor):Bool
		return Native.motionAvailable(sensor);

	public static function isActive(sensor:MotionSensor):Bool
		return Native.motionActive(sensor);

	public static function start(sensor:MotionSensor, updatesPerSecond:Float = 60):Void
		Native.motionStart(sensor, updatesPerSecond > 0 ? 1 / updatesPerSecond : 1 / 60);

	public static function stop(sensor:MotionSensor):Void
		Native.motionStop(sensor);

	public static function stopAll():Void
		Native.motionStopAll();

	public static function enableShakeDetection(threshold:Float = 2.2):Void
		Native.motionSetShakeDetection(true, threshold);

	public static function disableShakeDetection():Void
		Native.motionSetShakeDetection(false, 0);

	public static function getAcceleration():MotionVector
		return vector(ACCELEROMETER, 0);

	public static function getRotationRate():MotionVector
		return vector(GYROSCOPE, 0);

	public static function getMagneticField():MotionVector
		return vector(MAGNETOMETER, 0);

	public static function getGravity():MotionVector
		return vector(DEVICE_MOTION, 3);

	public static function getUserAcceleration():MotionVector
		return vector(DEVICE_MOTION, 6);

	public static function getDeviceRotationRate():MotionVector
		return vector(DEVICE_MOTION, 9);

	static function vector(sensor:MotionSensor, offset:Int):MotionVector
	{
		return {
			x: Native.motionValue(sensor, offset),
			y: Native.motionValue(sensor, offset + 1),
			z: Native.motionValue(sensor, offset + 2)
		};
	}

	static function get_roll():Float
		return Native.motionValue(MotionSensor.DEVICE_MOTION, 0);

	static function get_pitch():Float
		return Native.motionValue(MotionSensor.DEVICE_MOTION, 1);

	static function get_yaw():Float
		return Native.motionValue(MotionSensor.DEVICE_MOTION, 2);

	static function get_heading():Float
		return Native.motionValue(MotionSensor.DEVICE_MOTION, 12);

	static function get_relativeAltitude():Float
		return Native.motionValue(MotionSensor.ALTIMETER, 0);

	static function get_pressure():Float
		return Native.motionValue(MotionSensor.ALTIMETER, 1);
}
#end
