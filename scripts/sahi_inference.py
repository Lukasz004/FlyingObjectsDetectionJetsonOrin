import sahi as s
import sahi.predict as spr
import cv2 as cv
import time
from threading import Thread, get_ident
from argparse import ArgumentParser

def predictVideo(source, model_path):
    start_time = time.time()
    detectionModel = s.AutoDetectionModel.from_pretrained(
        model_type='yolov11',
        model_path=model_path,
        confidence_threshold=0.4,
        device = 'cpu'
    )
    cap = cv.VideoCapture(source)
    success, frame = cap.read()
    while success:
        result = spr.get_sliced_prediction(
            frame[..., ::-1],  # Convert BGR to RGB,
            detectionModel,
            slice_height=1280,
            slice_width=1280,
            overlap_height_ratio=0.2,
            overlap_width_ratio=0.2
        )
        
        object_prediction_list = result.object_prediction_list

        visualization_result = spr.visualize_object_predictions(
            image=frame,
            object_prediction_list=result.object_prediction_list,
            hide_labels=False,
        )

        visualized_frame = visualization_result['image']
        
        height, width = visualized_frame.shape[:2]
        resized = cv.resize(visualized_frame, (width // 2, height // 2))

        cv.namedWindow(f"{get_ident()}", cv.WINDOW_NORMAL)
        cv.imshow(f"{get_ident()}", resized)

        if cv.waitKey(1) & 0xFF == ord("q"):
            break

        success, frame = cap.read()
        print(f"FPS {get_ident()}: {1/(time.time()-start_time)}")
    
parser = ArgumentParser()
parser.add_argument("--fsources", nargs="*", type=str, help="Pliki wejsciowe")
parser.add_argument("--csources", nargs="*", type=str, help="Numery kamer")
args = parser.parse_args()

model_path = 'yolo11n.onnx'

#predictVideo(input_path, model_path)
if args.fsources is not None:
    for input_path in args.fsources:
        Thread(target=predictVideo, args=(input_path, model_path)).start()

if args.csources is not None:
    for input_path in args.csources:
        Thread(target=predictVideo, args=(int(input_path), model_path)).start()

time.sleep(1000)
