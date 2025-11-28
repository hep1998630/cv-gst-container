import cv2
import time
from ultralytics import YOLO 


# --- GStreamer Pipeline for Webcam (Linux) ---
# v4l2src: Video for Linux 2 source element, selects the camera device.
# device=/dev/video0: Specifies the first video device. Change if needed.
# ! video/x-raw, width=640, height=480, framerate=30/1: Negotiates the stream capabilities (CAPS).
# ! videoconvert: Converts the camera's raw format (e.g., YUY2) to a format OpenCV can use (BGR).
# ! appsink: The sink element required by cv2.VideoCapture to receive the frames.
WEBCAM_PIPELINE = (
    "v4l2src device=/dev/video0 ! "
    "video/x-raw, width=640, height=480, framerate=30/1 ! "
    "videoconvert ! "
    "appsink"
)

def run_webcam_stream():
    # Use cv2.CAP_GSTREAMER to force OpenCV to use the pipeline string
    cap = cv2.VideoCapture(WEBCAM_PIPELINE, cv2.CAP_GSTREAMER)
    model = YOLO("yolov8m.pt")

    if not cap.isOpened():
        print("Error: Webcam pipeline failed to open.")
        print("Please check if your webcam device is /dev/video0 and if the container has /dev/video0 mounted.")
        return

    print("Webcam stream started. Press 'q' to quit.")
    
    start_time = time.time()
    frame_count = 0

    while True:
        ret, frame = cap.read()
        
        if not ret:
            print("Error: Cannot read frame from camera.")
            break


        results = model(frame)    
        frame_count += 1
        # cv2.imwrite(f"frame.jpg", frame)
        
        # Display the frame
        cv2.imshow('Webcam Stream (GStreamer)', results[0].plot())

        if cv2.waitKey(1) & 0xFF == ord('q'):
            break

    # Calculate and display FPS
    elapsed_time = time.time() - start_time
    if elapsed_time > 0:
        fps = frame_count / elapsed_time
        print(f"Total Frames: {frame_count}, Elapsed Time: {elapsed_time:.2f}s, FPS: {fps:.2f}")

    cap.release()
    cv2.destroyAllWindows()

if __name__ == '__main__':
    run_webcam_stream()