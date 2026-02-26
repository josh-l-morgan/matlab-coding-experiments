function[L1]=filter(g0,g1,L1,threshold)
%if several surrounding pixeles similarly deviate from its median, 
%then it passes

[y,x]=size(L1);
for yy=2:y-1,for xx=2:x-1
        if abs(L1(yy,xx))>0, %do all
            edge=0;
            for yyy=yy-1:yy+1,for xxx=xx-1:xx+1
                    if abs(g0(yyy,xxx)-g0(yy,xx))<threshold
                        edge=edge+1;
                    end %if edge
                end, end %end yyy xxx
            if edge<=3, L1(yy,xx)=0; end %replace with median
        end %if deviates
    end,end