function selected_params = adjust_filter_gui(frame, shape, mean_shape)
    roi_params = initroi(mean_shape, [200, 200], [0, 0], [1, 1], 'similarity');
    face_alinhada = extractroi(frame, shape, roi_params);

    selected_params = [77, 135, 133, 180]; % Default
    final_values = selected_params;        % This will be updated and returned

    f = figure('Name', 'Adjust Skin Filter', 'NumberTitle', 'off', 'Position', [100 100 900 400]);
    sliders = {'Cb Min', 'Cb Max', 'Cr Min', 'Cr Max'};
    default = selected_params;
    uisl = gobjects(1,4);
    ax = axes(f, 'Units', 'pixels', 'Position', [350 50 400 300]);

    for i = 1:4
        uicontrol(f, 'Style', 'text', 'Position', [20, 370 - i*50, 70, 20], 'String', sliders{i});
        uisl(i) = uicontrol(f, 'Style', 'slider', ...
            'Min', 0, 'Max', 255, 'Value', default(i), ...
            'SliderStep', [1/255, 10/255], ...
            'Position', [100, 370 - i*50, 200, 20], ...
            'Callback', @(~,~) updatePreview());

    end

    uicontrol(f, 'Style', 'pushbutton', 'String', 'Done', ...
        'Position', [150 50 100 40], ...
        'Callback', @(src, event) doneAndClose());

    updatePreview();
    uiwait(f);  % Wait until the figure is closed

    selected_params = final_values;

    function updatePreview()
        try
            params = round([uisl(1).Value, uisl(2).Value, uisl(3).Value, uisl(4).Value]);
            Cb_min = params(1); Cb_max = params(2);
            Cr_min = params(3); Cr_max = params(4);
            skinImage = rgb2ycbcr(face_alinhada);
            Cb = skinImage(:,:,2); Cr = skinImage(:,:,3);
            skin_mask = (Cb >= Cb_min & Cb <= Cb_max) & (Cr >= Cr_min & Cr <= Cr_max);
            roi_frame = bsxfun(@times, face_alinhada, cast(skin_mask, 'like', face_alinhada));
            imshow(uint8(roi_frame), 'Parent', ax);
            drawnow;
        catch
            % Safe fallback on slider or GUI errors
        end
    end

    function doneAndClose()
        final_values = round([uisl(1).Value, uisl(2).Value, uisl(3).Value, uisl(4).Value]);
        uiresume(f);  % Resume execution
        close(f);     % Now safe to close
    end
end

