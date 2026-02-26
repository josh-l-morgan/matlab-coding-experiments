
colormap jet(100)
subplot(2,1,1)
for i = 1:10000
    
    col = mod(i,100)+1;
    
    subplot(2,1,1)
    image(1:100)
hold on
    scatter(col,1,'k')
    hold off
    subplot(2,1,2)

    image(col);
    pause(.001)
end