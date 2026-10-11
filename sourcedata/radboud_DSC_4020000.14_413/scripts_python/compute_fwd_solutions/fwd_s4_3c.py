import duneuropy as dp
import numpy as np
import scipy.io as sio
import time

time_config = time.time()

input_path = 'path2repo_validationSeeg/input_python/'
output_path = 'path2repo_validationSeeg/output_python/'

config = {
    'type' : 'fitted',
    'solver_type' : 'cg',
    'element_type' : 'hexahedron',
    'volume_conductor' : {
        'grid.filename' : input_path+'mesh_3c_s4.msh',
        'tensors.filename' : input_path+'cond3c.cnd',
        'tensors.offset' : 1
    },
    'solver' : {
        'edge_norm_type' : 'houston',
        'scheme' : 'sipg',
        'penalty' : 0.4,
        'weights' : True,
        'reduction' : 1e-12,
        'fixDOF' : True,
        'verbose' : 3
    }
}
driver = dp.MEEGDriver3d(config)
print("--- %s seconds for config ---" % (time.time() - time_config))


driver.write({'format' : 'vtk', 'filename' : output_path+'mesh_3c_s4', 'anisotropy.enable' : False})


# load the electrodes

e = sio.loadmat(input_path+'elec_s4.mat')
elec = [dp.FieldVector3D(t) for t in e['elec_s4'][0][0][1].tolist()]

driver.setElectrodes(elec, {
        'type' : 'closest_subentity_center',
        'codims' : 3 
    })

# load the dipole
d_p = sio.loadmat(input_path+'dipole_pos_s4.mat')
d_m = sio.loadmat(input_path+'dipole_ori_s4.mat')
dipPos = [dp.FieldVector3D(t) for t in d_p['dipole_pos_s4'].tolist()]
dipMom = [dp.FieldVector3D(t) for t in d_m['dipole_ori_s4'].tolist()]
dipoles = [dp.Dipole3d(p,m) for p,m in zip(dipPos, dipMom)]

# solve the fwd pb via the tm

configTM = {
    'solver' : {
        'reduction' : 1e-6
    }
}

time_config = time.time()
tm = driver.computeEEGTransferMatrix(configTM)
tm_seeg = np.array(tm[0])
np.save(output_path+'tm_s4_3c', tm_seeg)
print("--- %s seconds for tm ---" % (time.time() - time_config))

configSolverPI = {
    'solver' : {
        'reduction' : 1e-8
    },
    'only_post_process' : False,
    'source_model' : {
        'type' : 'partial_integration'
    },
    'post_process' :  False,
    'subtract_mean' : True
}
time_config = time.time()
solution_seeg = list()
seeg = driver.applyEEGTransfer(tm_seeg, dipoles, configSolverPI)
solution_seeg = np.array(seeg[0])
print("--- %s seconds for applying tm ---" % (time.time() - time_config))

np.save(output_path+'sol_tm_s4_3c', solution_seeg)

