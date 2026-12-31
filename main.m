videoFile = 'video.avi';
video = VideoReader(videoFile);

h = detector('new', 'shape_predictor_68_face_landmarks.dat');
m = detector('mean_shape', h);

% Find first frame with face
frame = [];
shape = [];
while hasFrame(video)
    temp = readFrame(video);
    faces = detector('detect', h, temp);
    if ~isempty(faces)
        shape = detector('fit', h, temp, faces(1,:));
        frame = temp;
        break;
    end
end

if isempty(frame)
    error('Nenhum rosto detectado no vídeo.');
end

% Step 1: Adjust Filter Parameters
selected_params = adjust_filter_gui(frame, shape, m);

% Step 2: Adjust Nose Offset
nose_offset = adjust_nose_offset_gui(frame, shape, m);

% Step 3: Process Video
process_video(videoFile, h, m, selected_params, nose_offset);

% ------------------ FINALIZAÇÃO ------------------
detector('delete', h);
