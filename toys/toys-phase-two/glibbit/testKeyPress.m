function figure_keypress
%     figure('KeyPressFcn',@printfig);
%     surf(peaks)
%     
%     function printfig(src,event)
%     % Callback to parse keypress event data to print a figure
%     event
%     src
%         if event.Character == 'p'
%             'bark'
%         end
%     end



figure('KeyPressFcn',@parseInputs)












end