# Contactless heart rate from face video

MATLAB code that estimates heart rate and heart rate variability from a normal video of someone's face, with no sensor on the skin. Each heartbeat slightly changes the colour of the skin, and that change can be measured (remote photoplethysmography, rPPG).

Group project for Fundamentals of Biosignals and Biomedical Imaging, BSc in Biomedical Engineering, Instituto Superior Técnico (2025).

## Steps

1. **Find the face** and its 68 landmarks in every frame, then align it (`process_video.m`)
2. **Choose the skin region**, leaving out the eyes, eyebrows and everything below the nose, with a skin colour filter that can be tuned in a small interface (`adjust_filter_gui.m`, `adjust_nose_offset_gui.m`)
3. **Average the red, green and blue values** of the skin in each frame
4. **Extract the pulse** with the POS method, using a 1.6 s sliding window and a 0.8 to 2.5 Hz Butterworth filter (`extract_pulse.m`)
5. **Detect the peaks** and compute heart rate, SDNN and RMSSD

Run `main.m`, then `extract_pulse.m` in the same session.

## Requirements

MATLAB with the Image Processing and Signal Processing toolboxes, a dlib-based face landmark toolbox providing `detector`, `initroi` and `extractroi`, and dlib's `shape_predictor_68_face_landmarks.dat`. These are not included.

## Limitations

The estimates were not checked against a reference such as an ECG. The videos are not included, to protect the people in them.
