import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common'; 

interface Plan {
  name: string;
  licenses: number;
  monthlyBasePrice: number;
  features: string[];
  isHighlighted: boolean;
  buttonText: string;
}

@Component({
  selector: 'app-parametre-paiement',
  templateUrl: './parametre-paiement.component.html',
  styleUrls: ['./parametre-paiement.component.css']
})
export class ParametrePaiementComponent implements OnInit {


  // --- Propriétés d'État ---
  isYearly: boolean = false;
  currentPlanName: string = 'AGENCY'; // Simule le plan actuel de l'utilisateur (peut être chargé depuis un service)
  isModalOpen: boolean = false;
  // --- Données des Plans ---
  plans: Plan[] = [
    {
      name: 'FREE',
      licenses: 1,
      monthlyBasePrice: 0,
      features: [
        'pricing.plans.free.features.markdowns',
        'pricing.plans.free.features.sync',
        'pricing.plans.free.features.campaigns'
      ],
      isHighlighted: false,
      buttonText: 'pricing.plans.free.button'
    },
    {
      name: 'SOLO',
      licenses: 1,
      monthlyBasePrice: 12,
      features: [
        'pricing.plans.solo.features.freeFeatures',
        'pricing.plans.solo.features.advancedFeatures',
        'pricing.plans.solo.features.emailSupport'
      ],
      isHighlighted: false,
      buttonText: 'pricing.plans.solo.button'
    },
    {
      name: 'AGENCY',
      licenses: 5,
      monthlyBasePrice: 49,
      features: [
        'pricing.plans.agency.features.soloFeatures',
        'pricing.plans.agency.features.advancedFeatures',
        'pricing.plans.agency.features.prioritySupport'
      ],
      isHighlighted: true, // Plan mis en avant
      buttonText: 'pricing.plans.agency.button'
    },
    {
      name: 'TEAM',
      licenses: 10,
      monthlyBasePrice: 89,
      features: [
        'pricing.plans.team.features.agencyFeatures',
        'pricing.plans.team.features.onboarding',
        'pricing.plans.team.features.teamDashboard',
        'pricing.plans.team.features.advancedReports'
      ],
      isHighlighted: false,
      buttonText: 'pricing.plans.team.button'
    },
    {
      name: 'ENTREPRISE',
      licenses: 50,
      monthlyBasePrice: 290,
      features: [
        'pricing.plans.enterprise.features.teamFeatures',
        'pricing.plans.enterprise.features.dedicatedSupport',
        'pricing.plans.enterprise.features.customFeatures',
        'pricing.plans.enterprise.features.accountManager'
      ],
      isHighlighted: false,
      buttonText: 'pricing.plans.enterprise.button'
    }
  ];

  ngOnInit(): void {
    // Aucune logique complexe à l'initialisation pour cet exemple.
  }

  /**
   * Calcule le prix mensuel en fonction du mode (annuel ou mensuel).
   * Applique la réduction annuelle (équivalent à 10 mois payés sur 12).
   * @param monthlyBasePrice Le prix de base mensuel du plan.
   * @returns Le prix calculé à afficher.
   */
  getPrice(monthlyBasePrice: number): number {
    if (monthlyBasePrice === 0) {
      return 0; // Le plan GRATUIT reste à 0
    }
    const yearlyMonthsPaid = 10;
    return this.isYearly
      ? Math.round((monthlyBasePrice * yearlyMonthsPaid) / 12)
      : monthlyBasePrice;
  }

  /**
   * Bascule entre le mode de tarification mensuel et annuel.
   * @param value 'true' pour annuel, 'false' pour mensuel.
   */
  togglePricing(value: boolean): void {
    this.isYearly = value;
  }

  /**
   * Vérifie si le plan donné est le plan actuel de l'utilisateur.
   * @param planName Le nom du plan à vérifier.
   * @returns 'true' si c'est le plan actuel.
   */
  isCurrentPlan(planName: string): boolean {
    return this.currentPlanName === planName;
  }

  /**
   * Simule l'action au clic sur le bouton du plan.
   * @param planName Le nom du plan sélectionné.
   */
 callToAction(planName: string): void {
  if (this.isCurrentPlan(planName)) {
    return;
  }

  const clientId = this.id_client; // 🔹 ID utilisateur depuis le composant
  const apiUrl = 'https://www.insim.app:3008'; // ton backend Node

  // 🔸 Lien avec support mensuel/annuel
  window.open(`${apiUrl}/api/create-payment-link?plan=${planName}&client_id=${clientId}&isYearly=${this.isYearly}`, '_blank');
}


  /**
   * Ouvre la modal des fonctionnalités avancées.
   */
  openAdvancedFeaturesModal(): void {
    this.isModalOpen = true;
    document.body.style.overflow = 'hidden';
  }

  /**
   * Ferme la modal des fonctionnalités avancées.
   */
  closeAdvancedFeaturesModal(): void {
    this.isModalOpen = false;
    document.body.style.overflow = 'auto';
  }
}
