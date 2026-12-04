from my_project.auth.dao.general_dao import GeneralDAO
from my_project.auth.domain.animator import Animator


class AnimatorDAO(GeneralDAO):
    _domain_type = Animator

    def find_agencies_by_animator_id(self, animator_id: int):
        animator = self.find_by_id(animator_id)
        return animator.agencies if animator else None

    def find_specializations_by_animator_id(self, animator_id: int):
        animator = self.find_by_id(animator_id)
        return animator.specializations if animator else None
