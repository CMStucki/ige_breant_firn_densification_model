# compare_inputs.py

'''
This script compares the input files for the LDC model with the output files from the EDC model.
Author : CMStucki, 2025
'''

import numpy as np
import matplotlib.pyplot as plt
import matplotlib as mpl
import matplotlib.patches as patches

mpl.rcParams['font.size'] = 14


edc = np.loadtxt('formatted_EDC_input.r')
ldc = np.loadtxt('formatted_LDC_input.r')


tmin = 115
tmax = 133

#%%
########################################
# ---------- Depth profile -------------
########################################


# fig, ax1 = plt.subplots()

# ax1.plot(edc[:,1], edc[:,0], label='EDC input 2023')
# ax1.plot(ldc[:,1], ldc[:,0], label='LDC input 2023')
# ax1.invert_yaxis()
# ax1.set_xlabel('Age (yr BP)')
# ax1.set_ylabel('Depth (m)')
# ax1.legend()

# plt.show()
 #%%
########################################
# ------------- Time series ------------
########################################

fig, ax = plt.subplots(3,1,figsize=(12,7), sharex=True)

ax[0].spines['bottom'].set_visible(False)
ax[0].spines['right'].set_visible(True)
ax[0].spines['left'].set_visible(False)
ax[0].spines['top'].set_visible(False)
ax[0].yaxis.tick_right()
ax[0].tick_params(left=False, right=True,bottom=False)
ax[0].yaxis.set_label_position("right")

ax[0].plot(edc[:,1]*1e-3, edc[:,2]/2, label=r'$\Delta T$ = 6°C', color='red', linestyle='-', linewidth=1)
ax[0].plot(edc[:,1]*1e-3, edc[:,2], label=r'$\Delta T$ = 12°C', color='firebrick', linestyle='-', linewidth=1)
ax[0].set_ylim(-11.5,6.5)


ax[1].spines['top'].set_visible(False)
ax[1].spines['right'].set_visible(False)
ax[1].spines['left'].set_visible(True)
ax[1].spines['bottom'].set_visible(False)

ax[1].plot(edc[:,1]*1e-3, edc[:,3]*10, label='DC', color='deepskyblue', linestyle='-', linewidth=1) # *10 : cm w eq /yr to kg/m²/yr
ax[1].plot(ldc[:,1]*1e-3, ldc[:,3]*10, label='LDC', color='blue', linestyle='-', linewidth=1)
ax[1].set_ylim(5,49.9)

# ax1.set_xscale('log')
ax[0].invert_xaxis()
ax[0].set_xlim(96, 158)
ax[2].set_xlabel('Age (ka BP)')
ax[0].set_ylabel('$\Delta$Temperature (°C)', color='firebrick')
ax[1].set_ylabel('Accumulation (kg/m²/a)',color='blue')
ax[2].set_ylabel('$Ca^{2+}$ concentration (ng/g)', color='green')

ax[2].spines['bottom'].set_visible(False)
ax[2].spines['right'].set_visible(True)
ax[2].spines['left'].set_visible(False)
ax[2].spines['top'].set_visible(False)
ax[2].yaxis.tick_right()
ax[2].tick_params(left=False, right=True,bottom=False)
ax[2].yaxis.set_label_position("right")

# ax[2].plot(edc[:,1]*1e-3, edc[:,4], label='DC', color='limegreen', linestyle='-', linewidth=1)
ax[2].plot(ldc[:,1]*1e-3, ldc[:,4], color='green', linestyle='-', linewidth=1)
# logscale
ax[2].set_yscale('log')
ax[2].set_ylim(4e-1, 1.5e2)


# Adjust y-limits to ensure continuity
# y_limits = [ax[i].get_ylim() for i in range(3)]
# print(y_limits)
# global_y_min = min(ylim[0] for ylim in y_limits)
# global_y_max = max(ylim[1] for ylim in y_limits)

# for i in range(3):
#     ax[i].set_ylim(y_limits[i])
#     ax[i].fill_betweenx(ax[i].get_ylim(), tmin, tmax, color='lightgrey', edgecolor='none', alpha=0.75)

# # Calculate the overall y-range for the figure
# y_mins = [ax[i].get_ylim()[0] for i in range(3)]
# y_maxs = [ax[i].get_ylim()[1] for i in range(3)]
# figure_y_min = min(y_mins)
# figure_y_max = max(y_maxs)

# # Shade the region across all subplots using the overall y-range
# for i in range(3):
#     ax[i].fill_betweenx([figure_y_min, figure_y_max], 110e3, 138e3, color='grey', alpha=0.5)


ax[0].legend()
ax[1].legend(loc='upper left')
# ax[2].legend()
for i in range(0,3):
    ax[i].grid(True, axis='x')

plt.tight_layout()
plt.subplots_adjust(hspace=0)

# Plage x à mettre en valeur
x_start, x_end = 128, 132

# Convertir les coordonnées x en coordonnées normalisées de la figure
# (car fig.transFigure utilise des coordonnées entre 0 et 1)

x0_norm = ax[0].get_position().x0
x1_norm = ax[0].get_position().x1



xlim = ax[0].get_xlim()
x_start_norm = x0_norm + (x_start - xlim[0]) / (xlim[1] - xlim[0]) * (x1_norm - x0_norm)
x_end_norm = x0_norm + (x_end - xlim[0]) / (xlim[1] - xlim[0]) * (x1_norm - x0_norm)
width_norm = x_end_norm - x_start_norm

# Position y normalisée (0 = bas de la figure, 1 = haut de la figure)
y0_norm = ax[0].get_position().y1  # Haut du premier subplot

yn_norm = ax[2].get_position().y0  # Bas du dernier subplot
height_norm = y0_norm - yn_norm

# Créer le rectangle
rect = patches.Rectangle(
    (x_start_norm, yn_norm),  # Coin inférieur gauche (coordonnées normalisées)
    width_norm,  # Largeur (plage x normalisée)
    height_norm,  # Hauteur (normalisée)
    linewidth=1,
    edgecolor='None',
    facecolor='tab:red',
    alpha=0.1,
    transform=fig.transFigure,
    figure=fig
)

# Ajouter le rectangle à la figure
fig.patches.extend([rect])

# Plage x à mettre en valeur
x_start2, x_end2 = 138, 142


x_start_norm2 = x0_norm + (x_start2 - xlim[0]) / (xlim[1] - xlim[0]) * (x1_norm - x0_norm)
x_end_norm2 = x0_norm + (x_end2 - xlim[0]) / (xlim[1] - xlim[0]) * (x1_norm - x0_norm)
width_norm2 = x_end_norm2 - x_start_norm2


# Créer le rectangle
rect2 = patches.Rectangle(
    (x_start_norm2, yn_norm),  # Coin inférieur gauche (coordonnées normalisées)
    width_norm2,  # Largeur (plage x normalisée)
    height_norm,  # Hauteur (normalisée)
    linewidth=1,
    edgecolor='None',
    facecolor='tab:blue',
    alpha=0.1,
    transform=fig.transFigure,
    figure=fig
)

# Ajouter le rectangle à la figure
fig.patches.extend([rect2])

# ax[2].text(130, 1e2, 'MIS5', ha='center', va='bottom', color='tab:red', 
# # bbox=dict(facecolor='white', alpha=0.9, edgecolor='red')
# )


# ax[2].text(140, 1e2, 'MIS6', ha='center', va='bottom', color='tab:blue', 
# # bbox=dict(facecolor='white', alpha=0.9, edgecolor='red')
# )


# plt.savefig('input_comparison.png', dpi=300)
plt.savefig('figA01.pdf', dpi=300)
# plt.show()
# %%

# Difference in accumulation between DC and LDC over 96 - 158 kyrBP

# Remove points after 96kyrBP
edct_cond = np.where((96000<=edc[:,1]))
edct_deg = edc[:,1][edct_cond] # time scale
edca_deg = edc[:,3][edct_cond] # accu
# Remove points before 158kyrBP
edct_cond = np.where(edct_deg<=158000)
edct_deg = edct_deg[edct_cond]
edca_deg = edca_deg[edct_cond]

ldca_deg = np.interp(edct_deg, ldc[:,1], ldc[:,3])
print(f'Accu difference LDC - DC : {np.mean(ldca_deg - edca_deg)} - {np.std(ldca_deg - edca_deg)}')
print(f'Accu difference LDC - DC : {np.mean((ldca_deg - edca_deg)/edca_deg)} +- {np.std((ldca_deg - edca_deg)/edca_deg)} (abs)')

print(f'Accu difference LDC - DC : {np.mean((ldca_deg - edca_deg)/ldca_deg)} +- {np.std((ldca_deg - edca_deg)/ldca_deg)} (relative)')
plt.plot(edct_deg, (ldca_deg - edca_deg)/edca_deg)
plt.grid()
# plt.show()