# Adapte le forum a la thematique CoproScope : categories, textes d'accueil, couleurs.
# Lance par adapter_forum.sh dans le conteneur du forum. Idempotent : peut etre relance.
# Aucune donnee reelle : uniquement des textes de presentation du produit.

admin = User.find_by_username(ENV["FORUM_ADMIN_USER"]) || Discourse.system_user
CHARTE = { petrole: "1B6A82", orange: "E8731A", encre: "14232A", fond: "F4F7F8" }

# --- Couleurs (charte : petrole, orange de marque, encre) ---
schema = ColorScheme.find_by(name: "CoproScope") || ColorScheme.new(name: "CoproScope", via_wizard: false)
couleurs = {
  "primary" => CHARTE[:encre], "secondary" => "FFFFFF", "tertiary" => CHARTE[:petrole],
  "quaternary" => CHARTE[:orange], "header_background" => "FFFFFF", "header_primary" => CHARTE[:encre],
  "highlight" => "F6D9BF", "danger" => "B3261E", "success" => "1B7F4B", "love" => "C2185B",
}
if schema.new_record?
  schema.colors = couleurs.map { |nom, hex| ColorSchemeColor.new(name: nom, hex: hex) }
  schema.save!
else
  couleurs.each do |nom, hex|
    c = schema.colors.find_by(name: nom) || schema.colors.build(name: nom)
    c.hex = hex
    c.save!
  end
end
theme = Theme.find_default
theme.update!(color_scheme_id: schema.id) if theme

# --- Categories ---
# [nom, couleur, texte de description]
voulues = [
  ["Annonces", CHARTE[:orange], "Les nouveautés de CoproScope : versions, ouverture, événements. Seule l'équipe y publie."],
  ["Présentations", CHARTE[:petrole], "Dites qui vous êtes et comment vous gérez votre copropriété : taille, rôle (copropriétaire, conseil syndical, syndic bénévole). Pas de noms ni d'adresses de tiers."],
  ["Questions de copropriété", "2E7D8F", "Assemblées générales, charges, travaux, contrats, relations avec le syndic : posez vos questions, partagez votre expérience. Pas de conseil juridique personnalisé : renvoyez vers les textes et les professionnels."],
  ["Utiliser CoproScope", CHARTE[:petrole], "Comment faire avec le logiciel : documents, recherche, tickets, comptes, courriers."],
  ["Idées et retours", CHARTE[:orange], "Ce qui manque, ce qui gêne, ce qui vous aiderait. Chaque idée est lue ; les plus partagées guident la suite."],
  ["Signaler un problème", "B3261E", "Un comportement inattendu ? Décrivez ce que vous avez fait, ce que vous attendiez, ce qui s'est passé. Sans document ni donnée réelle."],
  ["Contribuer", CHARTE[:encre], "CoproScope est un logiciel libre : code, traductions, documentation, essais. Venez voir comment participer."],
]

# Les deux categories d'origine sont renommees plutot que supprimees.
if (c = Category.find_by(name: "General")) then c.update!(name: "Discussions libres", slug: "discussions-libres", color: "5B7C88") end
if (c = Category.find_by(name: "Site Feedback")) then c.update!(name: "Retours sur le forum", slug: "retours-sur-le-forum", color: "5B7C88") end

voulues.each do |nom, couleur, description|
  cat = Category.find_by(name: nom) || Category.new(name: nom, user: admin)
  cat.color = couleur
  cat.text_color = "FFFFFF"
  cat.save!
  # texte de description = premier message du sujet de la categorie
  if (sujet = cat.topic) && (premier = sujet.first_post)
    PostRevisor.new(premier, sujet).revise!(admin, { raw: description }, skip_validations: true) if premier.raw != description
  end
end

# Descriptions des deux categories d'origine
{
  "Discussions libres" => "Tout ce qui ne rentre dans aucune autre catégorie, tant que cela reste dans le sujet : la copropriété.",
  "Retours sur le forum" => "Une remarque sur le forum lui-même : son organisation, ses règles, son fonctionnement.",
}.each do |nom, description|
  cat = Category.find_by(name: nom)
  next unless cat && (sujet = cat.topic) && (premier = sujet.first_post)
  PostRevisor.new(premier, sujet).revise!(admin, { raw: description, title: "À propos de la catégorie #{nom}" }, skip_validations: true) if premier.raw != description || sujet.title != "À propos de la catégorie #{nom}"
end

# L'annonce est reservee a l'equipe : lecture pour tous, ecriture pour le personnel
annonces = Category.find_by(name: "Annonces")
annonces.set_permissions(everyone: :readonly, staff: :full)
annonces.save!

# --- Textes d'accueil ---
SiteSetting.title = "Forum CoproScope"
SiteSetting.site_description = "Le forum des copropriétaires qui gèrent eux-mêmes leur copropriété avec CoproScope."
SiteSetting.allow_uncategorized_topics = false

libres = Category.find_by(name: "Discussions libres")
accueil = Topic.where(category_id: libres.id, archetype: "regular", deleted_at: nil).where.not(id: libres.topic_id).order(:created_at).first
texte = <<~TXT
  Bienvenue sur le forum de CoproScope, le logiciel libre qui rend la gestion de la copropriété aux copropriétaires.

  **Ce qu'on fait ici**
  - Poser des questions de copropriété et partager ce qui a marché chez vous.
  - Apprendre à se servir de CoproScope et dire ce qui manque.
  - Contribuer au logiciel, qui est libre.

  **Les règles simples**
  1. **Aucune donnée personnelle de tiers.** Ni noms de voisins, ni adresses, ni numéros de lots, ni documents réels. Pseudonymisez ou résumez.
  2. **Pas de conseil juridique personnalisé.** On partage des expériences et des textes ; pour une situation précise, on consulte un professionnel.
  3. **Restez courtois.** On parle de copropriété, pas des personnes.

  Commencez par vous présenter dans la catégorie « Présentations ».
TXT
if accueil && (premier = accueil.first_post)
  PostRevisor.new(premier, accueil).revise!(admin, { raw: texte, title: "Bienvenue sur le forum de CoproScope" }, skip_validations: true)
end

puts "FORUM ADAPTE : #{Category.where(read_restricted: false).pluck(:name).join(', ')}"
