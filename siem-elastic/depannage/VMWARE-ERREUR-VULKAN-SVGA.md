# VMware Workstation - erreur Vulkan SVGA

## Symptôme

Au premier démarrage de `SIEM01`, VMware Workstation s'arrête avec l'erreur irréparable suivante :

```text
VERIFY bora\mks\backends\vulkan\vkrSwapchain.c:371
```

![Erreur Vulkan VMware](../../captures/siem/2026-07-16_siem_depannage_erreur-vulkan-vmware.png)

## Cause confirmée

Le journal `vmware.log` montre un arrêt du thread `svga` lors du chargement du moteur de présentation Vulkan avec le pilote graphique AMD de l'hôte. L'ISO Ubuntu, le stockage et la configuration réseau de la VM ne sont pas responsables de l'erreur.

## Solution appliquée

La VM étant arrêtée et VMware fermé, la ligne suivante a été ajoutée au fichier `SIEM01.vmx` :

```text
mks.enableVulkanPresentation = "FALSE"
```

Une copie `SIEM01.vmx.bak-before-vulkan-fix` a été créée avant la modification.

Cette option désactive uniquement la présentation Vulkan de la console VMware. Elle ne désactive pas les capacités de calcul du processeur et n'affecte pas Elasticsearch.

## Validation

Après application du correctif, `SIEM01` a démarré sur l'installateur Ubuntu et atteint l'écran de configuration du stockage sans nouvelle erreur SVGA.

## Référence

- [Broadcom - VMware Workstation error vkrSwapchain.c:371](https://knowledge.broadcom.com/external/article/418033/launching-a-windows-vm-console-on-vmware.html)

