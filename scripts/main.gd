extends Node3D

var joueur: CharacterBody3D
var vitesse := 6.0
var gravite := 20.0

func _ready():
    creer_commandes()
    creer_monde()
    creer_joueur()
    creer_camera()
    creer_lumiere()

func creer_commandes():
    var touches = {
        "gauche": KEY_A,
        "droite": KEY_D,
        "avant": KEY_W,
        "arriere": KEY_S
    }
    for action in touches:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var touche = InputEventKey.new()
        touche.physical_keycode = touches[action]
        InputMap.action_add_event(action, touche)

func creer_monde():
    var sol = StaticBody3D.new()
    add_child(sol)
    var forme = BoxShape3D.new()
    forme.size = Vector3(40, 1, 40)
    var collision = CollisionShape3D.new()
    collision.shape = forme
    collision.position.y = -0.5
    sol.add_child(collision)

    var mesh_sol = MeshInstance3D.new()
    var cube = BoxMesh.new()
    cube.size = Vector3(40, 1, 40)
    mesh_sol.mesh = cube
    mesh_sol.position.y = -0.5
    sol.add_child(mesh_sol)

    var materiau = StandardMaterial3D.new()
    materiau.albedo_color = Color(0.25, 0.65, 0.25)
    mesh_sol.material_override = materiau

    for x in range(-18, 19, 4):
        for z in range(-18, 19, 4):
            creer_cube(Vector3(x, 0.5, z), Vector3(1, 1, 1),
                Color(0.35, 0.75, 0.3))

func creer_cube(position_cube: Vector3, taille: Vector3, couleur: Color):
    var mesh = MeshInstance3D.new()
    var cube = BoxMesh.new()
    cube.size = taille
    mesh.mesh = cube
    mesh.position = position_cube
    var mat = StandardMaterial3D.new()
    mat.albedo_color = couleur
    mesh.material_override = mat
    add_child(mesh)

func creer_joueur():
    joueur = CharacterBody3D.new()
    joueur.position = Vector3(0, 1, 0)
    add_child(joueur)

    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.35
    capsule.height = 2.0
    var collision = CollisionShape3D.new()
    collision.shape = capsule
    joueur.add_child(collision)

    creer_partie(joueur, Vector3(0, 1.3, 0),
        Vector3(0.55, 0.8, 0.35), Color(0.05, 0.3, 1.0))
    creer_partie(joueur, Vector3(0, 2.0, 0),
        Vector3(0.55, 0.55, 0.55), Color(0.1, 0.45, 1.0))
    creer_partie(joueur, Vector3(-0.4, 1.3, 0),
        Vector3(0.2, 0.8, 0.2), Color(0.05, 0.3, 1.0))
    creer_partie(joueur, Vector3(0.4, 1.3, 0),
        Vector3(0.2, 0.8, 0.2), Color(0.05, 0.3, 1.0))
    creer_partie(joueur, Vector3(-0.18, 0.45, 0),
        Vector3(0.22, 0.8, 0.25), Color(0.03, 0.12, 0.5))
    creer_partie(joueur, Vector3(0.18, 0.45, 0),
        Vector3(0.22, 0.8, 0.25), Color(0.03, 0.12, 0.5))

func creer_partie(parent: Node3D, pos: Vector3, taille: Vector3, couleur: Color):
    var partie = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = taille
    partie.mesh = mesh
    partie.position = pos
    var mat = StandardMaterial3D.new()
    mat.albedo_color = couleur
    partie.material_override = mat
    parent.add_child(partie)

func creer_camera():
    var camera = Camera3D.new()
    camera.position = Vector3(0, 8, 12)
    camera.look_at(Vector3(0, 1, 0))
    add_child(camera)
    camera.current = true

func creer_lumiere():
    var lumiere = DirectionalLight3D.new()
    lumiere.rotation_degrees = Vector3(-50, -30, 0)
    lumiere.light_energy = 1.2
    add_child(lumiere)

func _physics_process(delta):
    if joueur == null:
        return
    var direction = Vector3(
        Input.get_axis("gauche", "droite"),
        0,
        Input.get_axis("avant", "arriere")
    ).normalized()
    joueur.velocity.x = direction.x * vitesse
    joueur.velocity.z = direction.z * vitesse
    if not joueur.is_on_floor():
        joueur.velocity.y -= gravite * delta
    else:
        joueur.velocity.y = 0
    joueur.move_and_slide()
