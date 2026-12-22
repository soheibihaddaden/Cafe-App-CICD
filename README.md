# Cafe-App : CI/CD avec Jenkins, Docker, Ansible et Kubernetes

Déploiement automatique d'un site statique (la carte d'un café) sur un cluster Kubernetes.
Le site sert de support : l'intérêt du projet est la chaîne qui va du commit au cluster.

```
Git ──► Jenkins ──► image Docker ──► Docker Hub ──► Ansible ──► Kubernetes
                    (tag = commit)                  (kubernetes.core)
```

## Le pipeline (`Jenkinsfile`)

| Étape | Ce qu'elle fait |
| --- | --- |
| Checkout | Récupère le code |
| Build Docker Image | Construit `soheibihdd/cafe-app:<commit>` |
| Push to Docker Hub | Publie l'image |
| Deploy to Kubernetes | Lance le playbook Ansible, qui attend la fin du déploiement |

Chaque image porte le numéro du commit : on sait toujours quelle version tourne, et on revient en arrière en redéployant l'ancien tag.

## Contenu du dépôt

```
Dockerfile              image Apache, sans root, port 8080
Jenkinsfile             pipeline
ansible/deploy.yml      création du namespace, déploiement, attente
ansible/inventory.ini   exécution en local (le playbook parle à l'API Kubernetes)
k8s/                    Deployment (2 réplicas, sondes) et Service (NodePort 30080)
index.html css js img   le site
```

## Essayer en local

Le site seul :

```bash
docker build -t cafe-app .
docker run --rm -p 8080:8080 cafe-app     # http://localhost:8080
```

Le déploiement, avec un cluster accessible par `kubectl` :

```bash
pip install ansible-core kubernetes
ansible-galaxy collection install kubernetes.core

ansible-playbook -i ansible/inventory.ini ansible/deploy.yml \
  --extra-vars "image=soheibihdd/cafe-app:<tag>"
```

Le site répond ensuite sur le port 30080 d'un nœud, ou avec :

```bash
kubectl -n cafe port-forward svc/cafe-app-svc 8080:80
```

Le namespace est `cafe` par défaut ; ajouter `namespace=<nom>` à `--extra-vars` pour en changer.

## Préparer Jenkins

- Plugins : Pipeline, Docker Pipeline, Credentials Binding.
- Sur l'agent : Docker, Ansible et la bibliothèque Python `kubernetes` (sous Debian/Ubuntu : `apt install ansible python3-kubernetes`).
  Si cette bibliothèque est dans un environnement virtuel, définir `K8S_PYTHON=/chemin/vers/venv/bin/python`.
- Identifiants à créer :

| Identifiant | Type | Usage |
| --- | --- | --- |
| `dockerhub-creds` | Nom d'utilisateur et mot de passe | Publier l'image |
| `kubeconfig-cafe` | Fichier secret | Accéder au cluster |

## Crédit

Design du site : [Tooplate 2121 Wave Cafe](https://www.tooplate.com/view/2121-wave-cafe).
