import cv2 as cv
from dataclasses import dataclass
import numpy as np
from ultralytics import YOLO
import time
from queue import Queue, Full, Empty
import threading
import argparse


#-----------------------------------------------------------------------------
#------------------------------dataclasses------------------------------------
#-----------------------------------------------------------------------------
@dataclass
class RegionOfInterest:
    x1: int
    y1: int
    x2: int
    y2: int
    Confidence: float
    YOLOClass: str 

@dataclass
class VideoInfo:
    videoHeight: int
    videoWidth: int
    numberOfLevels: int
    yoloInputSize:int
    overleap: int
    blockShift: int
    numberOfHeightBlocks: list[int]
    numberOfWidthBlocks: list[int]

#-----------------------------------------------------------------------------
#--------------------------------functions------------------------------------
#-----------------------------------------------------------------------------
def promote_globals(func):
    def wrapper(*args, **kwargs):
        names = func.__code__.co_varnames[:func.__code__.co_argcount]
        globals().update(dict(zip(names, args)))
        globals().update(kwargs)
        return func(*args, **kwargs)
    return wrapper

def calcIoU(region1, region2):
    ix1 = np.maximum(region1.x1, region2.x1)
    iy1 = np.maximum(region1.y1, region2.y1)
    ix2 = np.minimum(region1.x2, region2.x2)
    iy2 = np.minimum(region1.y2, region2.y2)

    intersectionArea = (ix2-ix1) * (iy2-iy1)

    region1Area = (region1.x2 - region1.x1) * (region1.y2 - region1.y1)
    region2Area = (region2.x2 - region2.x1) * (region2.y2 - region2.y1)

    iou = intersectionArea / (region1Area + region2Area - intersectionArea)
    return iou

def mergePredictions(prediction, tableOfPredicitons, actualLevel):
    merged = False
    if actualLevel > 0:
        for l in range(actualLevel):
            for i, p in enumerate(tableOfPredicitons[l]): 
                iou = calcIoU(p, prediction)
                if iou > 0.5:
                    merged = True
                    if p.Confidence > prediction.Confidence:
                        mergedClass = p.YOLOClass
                    else:
                        mergedClass = prediction.YOLOClass
                        
                    tableOfPredicitons[l][i] = RegionOfInterest(
                        x1=np.minimum(p.x1, prediction.x1),
                        x2=np.maximum(p.x2, prediction.x2),
                        y1=np.minimum(p.y1, prediction.y1),
                        y2=np.maximum(p.y2, prediction.y2),
                        Confidence=np.maximum(p.Confidence, prediction.Confidence),
                        YOLOClass=mergedClass
                    )
    if not merged:
        tableOfPredicitons[actualLevel].append(prediction)


def eliminateDoubledPredictions(tableOfPredictions):
    for level in range(len(tableOfPredictions)):
        resultTable = []
        for prediction in tableOfPredictions[level]:
            keep = True
            for compared in tableOfPredictions[level]:
                if compared == prediction:
                    break
                if compared.YOLOClass == prediction.YOLOClass:
                    iou = calcIoU(compared, prediction)
                    if iou > 0.2:
                        if compared.Confidence > prediction.Confidence:
                            prediction.Confidence = compared.Confidence
                        keep = False
                        break
            if keep:
                resultTable.append(prediction)
        tableOfPredictions[level] = resultTable


def showPredictions(outputFile=None):
    while True:
        if v or onlyfps:
            startTime = time.time()
        tableOfPredictions, frame = queueBC.get()
        if tableOfPredictions is None or frame is None:
            break
        poziom = 0
        for level in tableOfPredictions:
            for p in level:
                if v:
                    print(p,'\n', level, '\n\n')
                cv.rectangle(frame, (p.x1,p.y1), (p.x2, p.y2), (0,0,255), thickness=1)
            poziom += 1
        if outputFile is None and not onlyfps:
            cv.imshow(f"YOLO {threading.get_ident()}", frame)
        elif not onlyfps:
            outputFile.write(frame)
        if v or onlyfps:
            print(f"FPS {threading.get_ident()}: {1/(time.time()-startTime)}")

def showRadar(tableOfPredictions, originalFrame, multiplier, outputFile=None):
    poziom = 0
    radius = 5
    frame = np.zeros((int(originalFrame.shape[0]*multiplier), 
                  int(originalFrame.shape[1]*multiplier), 
                  3), dtype=np.uint8)
    for level in tableOfPredictions:
       for p in level:
            x = int((0.5*p.x1+0.5*p.x2)*multiplier)
            y = int((0.5*p.y1+0.5*p.y2)*multiplier)
    cv.circle(frame, (x, y), radius, (0,0,255), -1)
    if outputFile is None:
        cv.imshow('YOLO', frame)
    else:
        outputFile.write(frame)

def prepareImagePyramidGPU(numberOfLevels,initFrame):
    imagePyramid = []
    frame = initFrame
    for i in range(numberOfLevels):
        if i == 0:
            imagePyramid.insert(i+1, frame)
            continue
        new_x = frame.shape[1] // 2
        new_y = frame.shape[0] // 2
        gpu_frame = cv.cuda_GpuMat()
        gpu_frame.upload(frame)
        gpu_resized = cv.cuda.resize(gpu_frame, (new_x, new_y))
        gaussian_filter = cv.cuda.createGaussianFilter(
            srcType=gpu_resized.type(),
            dstType=gpu_resized.type(),
            ksize=(3, 3),
            sigma1=0
        )
        gpu_blurred = gaussian_filter.apply(gpu_resized)
        frame = gpu_blurred.download()
        imagePyramid.insert(i+1, frame)
    return imagePyramid

def prepareImagePyramidCPU(numberOfLevels, initFrame):
    imagePyramid = []
    frame = initFrame
    for i in range(numberOfLevels):
        if i == 0:
            imagePyramid.insert(i + 1, frame)
            continue
        tr = cv.GaussianBlur(frame, (3, 3), cv.BORDER_DEFAULT)
        tr = cv.resize(tr, (tr.shape[1] // 2, tr.shape[0] // 2), interpolation=cv.INTER_CUBIC)
        frame = tr
        imagePyramid.insert(i + 1, frame)
    return imagePyramid

def cutIntoBlocks(numberOfLevels, numberOfWidthBlocks, numberOfHeightBlocks, yoloInputSize, blockShift, imagePyramid):
    blocks = []
    blocks_data = []
    for level in range(numberOfLevels):
        k = 0
        for i in range(numberOfWidthBlocks[level]):
            for j in range(numberOfHeightBlocks[level]):
                xbase = yoloInputSize*i - i*blockShift
                ybase = yoloInputSize*j - j*blockShift
                x_end = min(xbase + yoloInputSize, imagePyramid[level].shape[1])
                y_end = min(ybase + yoloInputSize, imagePyramid[level].shape[0])
                blockFrame = imagePyramid[level][ybase:y_end, xbase:x_end]
                k += 1
                blocks.append(blockFrame)
                blocks_data.append((xbase, ybase, level))
    return blocks, blocks_data

def predict(max_batch_size, videoInfo):
    model = YOLO(modelPath)
    while True:
        blocks, blocks_data, frame = queueAB.get()
        if blocks is None or blocks_data is None or frame is None:
            queueBC.put((None, None))
            break

        predictions = [[] for level in range(videoInfo.numberOfLevels)]
        #predykcja tylko klasy airplane
        results = []
        for i in range(0, len(blocks), max_batch_size):
            batch = blocks[i:i+max_batch_size]
            results += model(
                batch, 
                imgsz=videoInfo.yoloInputSize, 
                #classes=[4], 
                conf=0.45, 
                verbose=False)

        for data, result in zip(blocks_data, results):
            xbase, ybase, level = data
            boxes = result.boxes
            for box in boxes:
                x1, y1, x2, y2 = box.xyxy[0].tolist()
                YOLOClass = model.names[int(box.cls[0].item())]
                conf = float(box.conf[0].item())
                prediction = RegionOfInterest(
                x1=int((x1+xbase)*pow(2,level)),
                y1=int((y1+ybase)*pow(2,level)),
                x2=int((x2+xbase)*pow(2,level)),
                y2=int((y2+ybase)*pow(2,level)),
                Confidence=conf,
                YOLOClass=YOLOClass
                )
                mergePredictions(prediction=prediction, tableOfPredicitons=predictions, actualLevel=level)
        eliminateDoubledPredictions(predictions)
        queueBC.put((predictions, frame))        

def collectFrame():
    success, frame = capture.read()
    return success, frame

def initMethod():
    success, frame = collectFrame()
    if not success:
        exit
    videoHeight = frame.shape[0]
    videoWidth = frame.shape[1]
    out = None
    if tofile is not None:
        fps = 30
        fourcc = cv.VideoWriter_fourcc(*'mp4v')
        out = cv.VideoWriter(tofile, fourcc, fps, (videoWidth, videoHeight))

    if v:
        print('Parametry obrazu:')
        print('Szerokosc:', videoWidth)
        print('Wysokosc:', videoHeight, '\n')

    yoloInputSize = 1280
    if v:
        print('Parametry YOLO:')
        print('Rozmiar:', yoloInputSize, '\n')

    numberOfLevels = round(max(videoHeight, videoWidth) / yoloInputSize -1)
    overleap = 50 #in %
    blockShift = overleap * yoloInputSize // 100
    numberOfHeightBlocks = []
    numberOfWidthBlocks = []
    for i in range(numberOfLevels):
        res = (videoHeight / (i + 1) - yoloInputSize) / blockShift + 1
        if int(res) == 0:
            numberOfHeightBlocks.append(1)
        else:
            numberOfHeightBlocks.append(int(res))
        res = (videoWidth / (i + 1) - yoloInputSize) / blockShift + 1
        if int(res) == 0:
            numberOfWidthBlocks.append()
        else:
            numberOfWidthBlocks.append(int(res))
    if v:
        print('Parametry metody:')
        print('Liczba poziomów piramidy:',numberOfLevels, '\n')
        print('Overleap:', overleap, '%')
        print('Przesuniecie blokowe (w pikselach):', blockShift)
        print('Liczba bloków na poszczególnych poziomach piramidy:(wysokosc)', numberOfHeightBlocks)
        print('Liczba bloków na poszczególnych poziomach piramidy(szerokosc)', numberOfWidthBlocks, '\n')

    return frame, VideoInfo(
        videoHeight,
        videoWidth,
        numberOfLevels,
        yoloInputSize,
        overleap,
        blockShift,
        numberOfHeightBlocks,
        numberOfWidthBlocks
    ), out

def prepareBlocks(initFrame, videoInfo):
    frame = initFrame
    while True:
        imagePyramid = prepareImagePyramidCPU(videoInfo.numberOfLevels, frame)
        blocks, blocks_data = cutIntoBlocks(
            videoInfo.numberOfLevels, 
            videoInfo.numberOfWidthBlocks, 
            videoInfo.numberOfHeightBlocks, 
            videoInfo.yoloInputSize, 
            videoInfo.blockShift, 
            imagePyramid
        )
        
        try:
            queueAB.put((blocks, blocks_data, imagePyramid[0]))
        except Full:
            pass

        success, frame = collectFrame()
        if not success:
            queueAB.put((None, None, None))
            break

        cv.waitKey(1)

@promote_globals
def predictFromCamera(cameraNumber, modelPath, onlyfps, radarMode, tofile, v, vv):
    global queueAB
    global queueBC
    global capture

    queueAB = Queue(maxsize=1)
    queueBC = Queue(maxsize=1)
    capture = cv.VideoCapture(cameraNumber)

    frame, info, out = initMethod()

    w1 = threading.Thread(target=prepareBlocks, args=(frame, info))
    w2 = threading.Thread(target=predict, args=(16, info))
    w3 = threading.Thread(target=showPredictions, args=(out,))

    w1.start()
    w2.start()
    w3.start()

    w1.join()
    w2.join()
    w3.join()
    #if args.radarmode and not args.tofile:
    #    showRadar(predictions, imagePyramid[0], 0.5)
    #elif args.radarmode and args.tofile:
    #    showRadar(predictions,imagePyramid[0], 0.5, outputFile=out)

@promote_globals
def predictFromVideo(filePath, modelPath, onlyfps, radarMode, tofile, v, vv):
    global queueAB
    global queueBC
    global capture

    queueAB = Queue(maxsize=1)
    queueBC = Queue(maxsize=1)
    capture = cv.VideoCapture(filePath)

    frame, info, out = initMethod()

    w1 = threading.Thread(target=prepareBlocks, args=(frame, info))
    w2 = threading.Thread(target=predict, args=(16, info))
    w3 = threading.Thread(target=showPredictions, args=(out,))

    w1.start()
    w2.start()
    w3.start()

    w1.join()
    w2.join()
    w3.join()
    #if args.radarmode and not args.tofile:
    #    showRadar(predictions, imagePyramid[0], 0.5)
    #elif args.radarmode and args.tofile:
    #    showRadar(predictions,imagePyramid[0], 0.5, outputFile=out)

#-----------------------------------------------------------------------------
#----------------------------parsing arguments--------------------------------
#-----------------------------------------------------------------------------
parser = argparse.ArgumentParser(description="Program do wykrywania statkow powietrznych na wideo")
parser.add_argument("--file", nargs="*", type=str, help="Lista plików wejsciowych")
parser.add_argument("--camera", nargs="*", type=int, help="Numery kamer")
parser.add_argument("--v", action="store_true", help="Włącza pierwszy poziom debugowania")
parser.add_argument("--vv", action="store_true", help="Włącza drugi poziom debugowania")
parser.add_argument("--model", type=str, required=True, help="Używany model YOLO")
parser.add_argument("--onlyfps", action="store_true", help="Nie wyświetla okna z predykcjami, a podaje tylko fps")
parser.add_argument("--radarmode", action="store_true", help="Na ekranie zamiast oryginalnego wideo będzie widoczny czarny ekran z kropkami")
parser.add_argument("--tofile",type=str,required=False, help="Umozliwia zapisanie wyjscia do pliku")
args = parser.parse_args()
if args.vv:
    args.v = True

#-----------------------------------------------------------------------------
#--------------------------------main code------------------------------------
#-----------------------------------------------------------------------------
if args.camera is None and args.file is None:
    raise RuntimeError('Nie podano żadnego źródła!')

threads = []
if args.camera is not None:
    for c in args.camera:
        t = threading.Thread(target=predictFromCamera, args=(c, args.model, args.onlyfps, args.radarmode, args.tofile, args.v, args.vv))
        threads.append(t)

if args.file is not None:
    for f in args.file:
        t = threading.Thread(target=predictFromCamera, args=(f, args.model, args.onlyfps, args.radarmode, args.tofile, args.v, args.vv))
        threads.append(t)

for t in threads:
    t.start()

for t in threads:
    t.join()