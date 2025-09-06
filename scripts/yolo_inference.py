import cv2 as cv
import time
from ultralytics import YOLO
from threading import Thread, get_ident
from argparse import ArgumentParser

def predictVideo(source, model_path):
    model = YOLO('yolo11n.engine')
    cap = cv.VideoCapture(source)
    success, frame = cap.read()
    while success:
        start_time = time.time()
        results = model(frame, verbose=False)
        annotated_frame = results[0].plot()

        height, width = annotated_frame.shape[:2]
        resized = cv.resize(annotated_frame, (width // 3, height // 3))

        #cv.namedWindow(f"{get_ident()}", cv.WINDOW_NORMAL)
        cv.imshow(f"{get_ident()}", resized)

        if cv.waitKey(1) & 0xFF == ord("q"):
            break

        success, frame = cap.read()
        print(f"FPS {get_ident()}: {1/(time.time()-start_time)}")
    
parser = ArgumentParser()
parser.add_argument("--fsources", nargs="*", type=str, help="Pliki wejsciowe")
parser.add_argument("--csources", nargs="*", type=str, help="Numery kamer")
parser.add_argument("--model", type=str, required=True, help="Uzywany model YOLO")
args = parser.parse_args()

model_path = args.model

threads = []
if args.fsources is not None:
    for input_path in args.fsources:
        t = Thread(target=predictVideo, args=(input_path, model_path)).start()
        threads.append(t)

if args.csources is not None:
    for input_path in args.csources:
        t = Thread(target=predictVideo, args=(int(input_path), model_path)).start()
        threads.append(t)

for t in threads:
    t.join()

