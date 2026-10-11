
# coding: utf-8

# In[1]:


import numpy as np
import itertools as it
import time
import pandas as pd
get_ipython().run_line_magic('matplotlib', 'inline')
import random
import matplotlib.pyplot as plt
import seaborn as sns
from pylab import *
import scipy.io as sio


# In[2]:


import matplotlib.pylab as pylab
params = {'legend.fontsize': 100, #'x-large',
          'figure.figsize': (50, 30),
         'axes.labelsize': 100,
         'axes.titlesize': 100,
         'xtick.labelsize':80,
         'ytick.labelsize':90,
         'xtick.major.pad': '60',
         'ytick.major.pad': '60'}
pylab.rcParams.update(params)


# In[3]:


path2output_matlab = 'path2repo_validationSeeg/output_matlab'
path2fig = 'path2repo_validationSeeg/figures'


# In[4]:


dt = sio.loadmat(path2output_matlab + '/dt_bin_s0.mat')
dist_bin = [dt['dt_bin_s0'][0][0][0][t][s] for t in range(len(dt['dt_bin_s0'][0][0][0])) for s in range(len(dt['dt_bin_s0'][0][0][0][0]))]


# In[5]:


r3 = sio.loadmat(path2output_matlab + '/rel_err_s0_3c_dist.mat')
re_s0_3c = [r3['rel_err_s0_3c_dist'][t][0] for t in range(len(r3['rel_err_s0_3c_dist'])) ]
r4 = sio.loadmat(path2output_matlab + '/rel_err_s0_4c_dist.mat')
re_s0_4c = [r4['rel_err_s0_4c_dist'][t][0] for t in range(len(r4['rel_err_s0_4c_dist'])) ]
r5 = sio.loadmat(path2output_matlab + '/rel_err_s0_5c_dist.mat')
re_s0_5c = [r5['rel_err_s0_5c_dist'][t][0] for t in range(len(r5['rel_err_s0_5c_dist'])) ]


# In[6]:


df = pd.DataFrame()
df['distances (mm)'] = dist_bin + dist_bin + dist_bin
df['relative error (%)'] = re_s0_3c + re_s0_4c + re_s0_5c
df['model'] = list(np.repeat('3C',int((len(re_s0_3c))))) + list(np.repeat('4C',int((len(re_s0_3c))))) +list(np.repeat('5C',int((len(re_s0_3c)))))


# In[7]:


n, bins, patches = plt.hist(dist_bin, 30, density=True, facecolor='gray', alpha=0.75)
frame1 = plt.gca()
frame1.axes.get_xaxis().set_ticks([])
frame1.axes.get_yaxis().set_ticks([])


savefig(path2fig + '/subj0_dist_hist.jpg',bbox_inches='tight', dpi=100)
plt.show()


# In[8]:



sns.boxplot(x="distances (mm)", y="relative error (%)", hue="model", data=df) #, palette = pal,whis = np.Inf) #, linewidth=10) #showfliers=False)  #, palette="PRGn")
ylim(0,15)
plt.gca().set_xticks([ 0,1,2, 3, 4, 5, 6, 7], minor=False)
plt.gca().set_xticklabels(['5-15','15-25', '25-35', '35-45','45-55','55-65','65-75','75-85'])

savefig(path2fig + '/subj0_dist_rmsbin.jpg',bbox_inches='tight', dpi=100)


# In[9]:


dt = sio.loadmat(path2output_matlab + '/dt_bin_s3.mat')
dist_bin = [dt['dt_bin_s3'][0][0][0][t][s] for t in range(len(dt['dt_bin_s3'][0][0][0])) for s in range(len(dt['dt_bin_s3'][0][0][0][0]))]


# In[10]:


r3 = sio.loadmat(path2output_matlab + '/rel_err_s3_3c_dist.mat')
re_s3_3c = [r3['rel_err_s3_3c_dist'][t][0] for t in range(len(r3['rel_err_s3_3c_dist'])) ]
r4 = sio.loadmat(path2output_matlab + '/rel_err_s3_4c_dist.mat')
re_s3_4c = [r4['rel_err_s3_4c_dist'][t][0] for t in range(len(r4['rel_err_s3_4c_dist'])) ]
r5 = sio.loadmat(path2output_matlab + '/rel_err_s3_5c_dist.mat')
re_s3_5c = [r5['rel_err_s3_5c_dist'][t][0] for t in range(len(r5['rel_err_s3_5c_dist'])) ]


# In[11]:


df = pd.DataFrame()
df['distances (mm)'] = dist_bin + dist_bin + dist_bin
df['relative error (%)'] = re_s3_3c + re_s3_4c + re_s3_5c
df['model'] = list(np.repeat('3C',int((len(re_s3_3c))))) + list(np.repeat('4C',int((len(re_s3_3c))))) +list(np.repeat('5C',int((len(re_s3_3c)))))


# In[12]:


n, bins, patches = plt.hist(dist_bin, 30, density=True, facecolor='gray', alpha=0.75)
frame1 = plt.gca()
frame1.axes.get_xaxis().set_ticks([])
frame1.axes.get_yaxis().set_ticks([])

savefig(path2fig + '/subj3_dist_hist.jpg',bbox_inches='tight', dpi=100)
plt.show()


# In[13]:


sns.boxplot(x="distances (mm)", y="relative error (%)", hue="model", data=df) #, palette = pal,whis = np.Inf) #, linewidth=10) #showfliers=False)  #, palette="PRGn")
plt.legend(loc='upper center')
ylim(0,30)
plt.gca().set_xticks([ 0,1,2, 3, 4, 5, 6, 7,8,9,10], minor=False)
plt.gca().set_xticklabels(['0-5','5-15','15-25', '25-35', '35-45','45-55','55-65','65-75','75-85','85-95','95-105'])
# plt.gca().set_xticklabels(['<5','<15','<25', '<35', '<45','<55','<65','<75','<85','<95','<105'])
plt.xticks(fontsize=60)
savefig(path2fig + '/subj3_dist_rmsbin.jpg',bbox_inches='tight', dpi=100)


# In[14]:


dt = sio.loadmat(path2output_matlab + '/dt_bin_s4.mat')
dist_bin = [dt['dt_bin_s4'][0][0][0][t][s] for t in range(len(dt['dt_bin_s4'][0][0][0])) for s in range(len(dt['dt_bin_s4'][0][0][0][0]))]


# In[15]:


r3 = sio.loadmat(path2output_matlab + '/rel_err_s4_3c_dist.mat')
re_s4_3c = [r3['rel_err_s4_3c_dist'][t][0] for t in range(len(r3['rel_err_s4_3c_dist'])) ]
r4 = sio.loadmat(path2output_matlab + '/rel_err_s4_4c_dist.mat')
re_s4_4c = [r4['rel_err_s4_4c_dist'][t][0] for t in range(len(r4['rel_err_s4_4c_dist'])) ]
r5 = sio.loadmat(path2output_matlab + '/rel_err_s4_5c_dist.mat')
re_s4_5c = [r5['rel_err_s4_5c_dist'][t][0] for t in range(len(r5['rel_err_s4_5c_dist'])) ]


# In[16]:


df = pd.DataFrame()
df['distances (mm)'] = dist_bin + dist_bin + dist_bin
df['relative error (%)'] = re_s4_3c + re_s4_4c + re_s4_5c
df['model'] = list(np.repeat('3C',int((len(re_s4_3c))))) + list(np.repeat('4C',int((len(re_s4_3c))))) +list(np.repeat('5C',int((len(re_s4_3c)))))


# In[17]:


n, bins, patches = plt.hist(dist_bin, 30, density=True, facecolor='gray', alpha=0.75)
frame1 = plt.gca()
frame1.axes.get_xaxis().set_ticks([])
frame1.axes.get_yaxis().set_ticks([])


savefig(path2fig + '/subj4_dist_hist.jpg',bbox_inches='tight', dpi=100)
plt.show()


# In[18]:


sns.boxplot(x="distances (mm)", y="relative error (%)", hue="model", data=df) #, palette = pal,whis = np.Inf) #, linewidth=10) #showfliers=False)  #, palette="PRGn")
plt.legend(loc='upper right')
ylim(0,15)
plt.gca().set_xticks([ 0,1,2, 3, 4, 5, 6, 7,8,9,10,11,12,13], minor=False)
plt.gca().set_xticklabels(['0-5','5-15','15-25', '25-35', '35-45','45-55','55-65','65-75','75-85','85-95','95-105','105-115','115-125','125-135'])
# plt.gca().set_xticklabels(['<5','<15','<25', '<35', '<45','<55','<65','<75','<85','<95','<105'])
plt.xticks(fontsize=40)

savefig(path2fig + '/subj4_dist_rmsbin.jpg',bbox_inches='tight', dpi=100)

