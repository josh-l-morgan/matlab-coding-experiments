


V = 0

reps = 1000

dose = 100;
doseNum = 10;
freq = 24;
decay = 0.95;
viewDays = 200;

val = zeros(reps,1);
dosed = 0;
doseCount = 0;
for r = 1:reps
    
    
    if doseCount < doseNum
        if  ~mod(r-1,freq)
            V = V + dose;
            dosed = 1;
            doseTime = r;
            doseCount = doseCount + 1;
        end
    end
   
   V = V*decay;
   
   if dosed
       if V<=(dose/2)
           halfLife = r-doseTime;
           dosed = 0;
           disp(sprintf('half life = %d',halfLife))
          
       end
   end
   
   
   subplot(2,1,1)
   val(r) = V;
   plot(val)
   xlim([1 r+1])
   drawnow
   
   if (r-doseTime) == viewDays
       subplot(2,1,2)
       p = plot(val(r-viewDays:r))
       hold on
       for d = 1:10
          atPercent = (val(doseTime+(24*d))/dose) * 100;
          
          plot([d*24 d*24],[0 dose],'g') 
          disp(sprintf('%0.1f%% at day %d',atPercent,d))
          if atPercent<5
              break
          end
       end
       
       %xlim([0 + viewDays])
       drawnow
   end
   
end












