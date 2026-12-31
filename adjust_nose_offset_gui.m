function nose_offset = adjust_nose_offset_gui(frame, shape, mean_shape)
    roi_params = initroi(mean_shape, [200, 200], [0, 0], [1, 1], 'similarity');
    face_alinhada = extractroi(frame, shape, roi_params);
    shape_alinhada = mean_shape * 200;

    nose_offset = 0;                % Default
    final_offset = nose_offset;    % Will be updated on Done

    f = figure('Name', 'Adjust Nose Offset', 'NumberTitle', 'off', 'Position', [100 100 800 400]);
    ax = axes(f, 'Units', 'pixels', 'Position', [200 50 400 300]);

    sld = uicontrol(f, 'Style', 'slider', ...
        'Min', -30, 'Max', 30, 'Value', 0, ...
        'Position', [100 370, 200, 20], ...
        'Callback', @(src, event) updateMask());

    uicontrol(f, 'Style', 'pushbutton', 'String', 'Done', ...
        'Position', [350 370 100 30], ...
        'Callback', @(src, event) doneAndClose());

    updateMask();
    uiwait(f);  % Wait until "Done" is pressed

    nose_offset = final_offset;

    function updateMask()
        try
            offset = round(sld.Value);
            mascara = true(200, 200);
            base_nariz = round(shape_alinhada(34,2)) + offset;
            mascara(base_nariz:end, :) = false;

            roi_frame = bsxfun(@times, face_alinhada, cast(mascara, 'like', face_alinhada));
            imshow(uint8(roi_frame), 'Parent', ax);
            drawnow;
        catch
            % Fail-safe in case figure is closing or slider is invalid
        end
    end

    function doneAndClose()
        final_offset = round(sld.Value);
        uiresume(f);
        close(f);
    end
end
