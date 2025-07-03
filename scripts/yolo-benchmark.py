#benchmark zainstalowego YOLO
#jugol
#2025

#https://docs.ultralytics.com/guides/nvidia-jetson/#best-practices-when-using-nvidia-jetson

from ultralytics import YOLO

modelList=["yolo11n.pt", "yolo11s.pt", "yolo11m.pt", "yolo11l.pt", "yolo11x.pt"]
#cocoList=["coco8.yaml", "coco128.yaml", "coco.yaml"]
cocoList=["coco.yaml"]

for c in cocoList:
    for m in modelList:
        # Load a YOLO11n PyTorch model
        model = YOLO(m)

        # Benchmark YOLO11n speed and accuracy on the COCO8 dataset for all all export formats
        results = model.benchmark(data=c, imgsz=640)
