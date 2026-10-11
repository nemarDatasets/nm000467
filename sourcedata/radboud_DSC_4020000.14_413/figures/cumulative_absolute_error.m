%% scripts to create Figure 2a of the manuscript (cumulative curves for the absolute error)
clear 
clc
close all

path2repo = '.../validationSeeg';


path2output_matlab = [path2repo,'/output_matlab'];
path2fig = [path2repo,'/figures'];

cd(path2output_matlab)


load abs_err_s0_3c
load abs_err_s0_4c 
load abs_err_s0_5c

load abs_err_s3_3c
load abs_err_s3_4c 
load abs_err_s3_5c

load abs_err_s4_3c
load abs_err_s4_4c 
load abs_err_s4_5c

%%
%s0
a_s0 = abs_err_s0_3c(:);
a_s0 = a_s0(~isnan(a_s0));
ll_s0 = length(a_s0);

b_s0 = abs_err_s0_4c(:);
b_s0 = b_s0(~isnan(b_s0));

c_s0 = abs_err_s0_5c(:);
c_s0 = c_s0(~isnan(c_s0));


%s3
a_s3 = abs_err_s3_3c(:);
a_s3 = a_s3(~isnan(a_s3));
ll_s3 = length(a_s3);

b_s3 = abs_err_s3_4c(:);
b_s3 = b_s3(~isnan(b_s3));

c_s3 = abs_err_s3_5c(:);
c_s3 = c_s3(~isnan(c_s3));

%s4
a_s4 = abs_err_s4_3c(:);
a_s4 = a_s4(~isnan(a_s4));
ll_s4 = length(a_s4);

b_s4 = abs_err_s4_4c(:);
b_s4 = b_s4(~isnan(b_s4));

c_s4 = abs_err_s4_5c(:);
c_s4 = c_s4(~isnan(c_s4));

%% 1.4: compute and visualize the cumulative relative frequency curve of absolute error for all subjects, for all models
close all
figure
         stairs(sort(a_s0),100*(1:ll_s0)/ll_s0,'linewidth',6)
hold on, stairs(sort(b_s0),100*(1:ll_s0)/ll_s0,'linewidth',4)
hold on, stairs(sort(c_s0),100*(1:ll_s0)/ll_s0,'linewidth',2)

hold on, stairs(sort(a_s3),100*(1:ll_s3)/ll_s3,'linewidth',6)
hold on, stairs(sort(b_s3),100*(1:ll_s3)/ll_s3,'linewidth',4)
hold on, stairs(sort(c_s3),100*(1:ll_s3)/ll_s3,'linewidth',2)

hold on, stairs(sort(a_s4),100*(1:ll_s4)/ll_s4,'linewidth',6)
hold on, stairs(sort(b_s4),100*(1:ll_s4)/ll_s4,'linewidth',4)
hold on, stairs(sort(c_s4),100*(1:ll_s4)/ll_s4,'linewidth',2)

xlim([0 100])
ylim([0 100])
y = 80;
line([0 10000],[y,y],'Color','black','LineStyle','--')
ylabel('electrode-pairs combinations (%)','FontSize',20 )
xlabel('absolute error (\muV)','FontSize',20)
grid on
% legend('sub1-3comp','sub1-4comp', 'sub1-5comp','sub2-3comp','sub2-4comp', 'sub2-5comp','sub3-3comp','sub3-4comp', 'sub3-5comp','Location','southeast')
legend('s1-3C','s1-4C', 's1-5C','s2-3C','s2-4C', 's2-5C','s3-3C','s3-4C', 's3-5C','Location','southeast')
set(gca,'FontSize',20), view(90,90),
set(gca, 'YDir','reverse')
% newcolors = flip({'#f1948a', '#cb4335', '#943126', '#76d7c4', '#17a589', '#117864', '#f9e79f', '#f1c40f', '#b7950b'});
newcolors = {'#90e4c1', '#137e6d', '#014d4e', '#ff474c', '#e50000', '#be0119', '#ffff84', '#fcb001', '#cb7723'};

colororder(newcolors)

saveas(gcf,[path2fig,'/abs_error'],'epsc')



