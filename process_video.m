function process_video(videoFile, h, m, selected_params, nose_offset)
    video = VideoReader(videoFile);
    sinal_RGB = [];
    Fs = round(video.FrameRate);
    frameIndex = 0;

    while hasFrame(video)
        frame = readFrame(video);
        frameIndex = frameIndex + 1;

        if size(frame, 3) == 1
            continue;
        end

        faces = detector('detect', h, frame);
        if isempty(faces)
            continue;
        end

        shape = detector('fit', h, frame, faces(1,:));
        roi_params = initroi(m, [200, 200], [0, 0], [1, 1], 'similarity');
        face_alinhada = extractroi(frame, shape, roi_params);
        shape_alinhada = m * 200;

        % ------------------ MÁSCARA INICIAL ------------------
        mascara = true(200, 200);

        % Excluir abaixo do nariz com offset
        base_nariz = round(shape_alinhada(34,2)) + nose_offset;
        mascara(base_nariz:end, :) = false;

        % ------------------ EXCLUSÃO DE OLHOS/SOBRANCELHAS ------------------
        exclude_regions = {
            vertcat(shape_alinhada(18:22,:), shape_alinhada(37:42,:));  % olho esquerdo + sobrancelha
            vertcat(shape_alinhada(23:27,:), shape_alinhada(43:48,:));  % olho direito + sobrancelha
        };

        for i = 1:length(exclude_regions)
            pontos = exclude_regions{i};
            hull_idx = convhull(pontos(:,1), pontos(:,2));
            hull_points = pontos(hull_idx, :);

            eye_mask = poly2mask(hull_points(:,1), hull_points(:,2), 200, 200);
            se = strel('disk', 3); % dilatar para cobrir melhor
            eye_mask = imdilate(eye_mask, se);

            mascara(eye_mask) = false;
        end

        % ------------------ FILTRAGEM POR COR DE PELE ------------------
        Cb_min = selected_params(1); Cb_max = selected_params(2);
        Cr_min = selected_params(3); Cr_max = selected_params(4);
        
        skinImage = rgb2ycbcr(face_alinhada);
        Cb = skinImage(:,:,2);
        Cr = skinImage(:,:,3);
        skin_mask = (Cb >= Cb_min & Cb <= Cb_max) & (Cr >= Cr_min & Cr <= Cr_max);

        % ------------------ COMBINAÇÃO DA MÁSCARA ------------------
        mascara_final = mascara & skin_mask;

        % ------------------ EXTRAÇÃO DO SINAL RGB ------------------
        roi_pixels = reshape(face_alinhada, [], 3);
        roi_pixels = roi_pixels(mascara_final(:), :);
        mean_rgb = mean(double(roi_pixels), 1);
        sinal_RGB = [sinal_RGB; mean_rgb];
        
        % ------------------ VISUALIZAÇÃO DOS PRIMEIROS 3 FRAMES ------------------
        if frameIndex <= 3
            roi_frame = bsxfun(@times, face_alinhada, cast(mascara_final, 'like', face_alinhada));
            figure;
            subplot(1,2,1); imshow(uint8(frame)); title(['Original Frame ', num2str(frameIndex)]);
            subplot(1,2,2); imshow(uint8(roi_frame)); title(['Final ROI - Frame ', num2str(frameIndex)]);
        end
    end

    % ------------------ FINALIZAÇÃO ------------------
    save('RGB_Signal.mat', 'sinal_RGB');
    disp('ROI + RGB Extraction Complete');
end
